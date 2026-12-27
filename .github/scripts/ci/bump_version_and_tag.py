#!/usr/bin/env python3
"""Bump pubspec version, commit to a branch, and open a PR against main."""

from __future__ import annotations

import os
import re
import subprocess
from pathlib import Path

import yaml

from common import fail, get_logger, run

logger = get_logger(__name__)

VERSION_LINE_PATTERN = re.compile(r"^(version:\s*)([^\s#]+)(\s*)(#.*)?$", re.MULTILINE)
SEMVER_PATTERN = re.compile(r"^(\d+)\.(\d+)\.(\d+)(?:\+(\d+))?$")


def parse_version(version: str) -> tuple[int, int, int, int]:
    """Parse a pubspec version into major, minor, patch, build components."""
    match = SEMVER_PATTERN.fullmatch(version)
    if not match:
        fail(logger, f"Invalid version in pubspec.yaml: {version}")
    major, minor, patch, build = match.groups()
    return int(major), int(minor), int(patch), int(build or "0")


def bump_version(version: str, *, tag_release: bool) -> str:
    """Increment patch only when tagging; otherwise increment build only."""
    major, minor, patch, build = parse_version(version)
    if tag_release:
        return f"{major}.{minor}.{patch + 1}+{build + 1}"
    return f"{major}.{minor}.{patch}+{build + 1}"


def replace_version_line(content: str, new_version: str) -> str:
    """Replace the pubspec version value while preserving the rest of the file."""
    match = VERSION_LINE_PATTERN.search(content)
    if not match:
        fail(logger, "Version line was not found in pubspec.yaml")
    prefix, _old_version, spacing, comment = match.groups()
    suffix = f"{spacing}{comment}" if comment else spacing
    return content[: match.start()] + f"{prefix}{new_version}{suffix}" + content[match.end() :]


def git(*args: str, check: bool = True, capture: bool = False) -> subprocess.CompletedProcess:
    """Run a git command."""
    return run(logger, "git", *args, check=check, capture=capture)


def gh(*args: str, check: bool = True, capture: bool = False) -> subprocess.CompletedProcess:
    """Run a GitHub CLI command."""
    return run(logger, "gh", *args, check=check, capture=capture)


def main() -> None:
    """Bump version in pubspec.yaml, commit to a branch, and open a PR."""
    ref = os.environ.get("GITHUB_REF", "")
    event = os.environ.get("GITHUB_EVENT_NAME", "")
    build_mode = os.environ.get("FLUTTER_BUILD_MODE", "").strip().lower()
    tag_release = ref.startswith("refs/tags/v")

    if event not in {"push"} or ref not in {"refs/heads/main"} and not tag_release:
        logger.info("Skipping version bump for ref=%s event=%s", ref, event)
        return
    if build_mode != "release":
        logger.info("Skipping version bump for FLUTTER_BUILD_MODE=%s", build_mode)
        return

    pubspec = Path("pubspec.yaml")
    if not pubspec.is_file():
        fail(logger, "pubspec.yaml was not found")

    content = pubspec.read_text(encoding="utf-8")
    data = yaml.safe_load(content) or {}
    version = str(data.get("version", "")).strip()
    if not version:
        fail(logger, "Version was not found in pubspec.yaml")

    new_version = bump_version(version, tag_release=tag_release)
    new_content = replace_version_line(content, new_version)
    pubspec.write_text(new_content, encoding="utf-8")
    logger.info("Bumped pubspec version from %s to %s (tag_release=%s)", version, new_version, tag_release)

    git("config", "user.name", "github-actions[bot]")
    git("config", "user.email", "41898282+github-actions[bot]@users.noreply.github.com")
    git("add", "pubspec.yaml")

    diff = git("diff", "--cached", "--quiet", check=False)
    if diff.returncode == 0:
        logger.info("No version change to commit")
        return

    bump_type = "patch" if tag_release else "build"
    safe_branch_version = new_version.replace("+", "-")
    branch_name = f"chore/bump-version-{safe_branch_version}"
    commit_msg = f"Bump version to {new_version} [skip ci]"

    git("checkout", "-b", branch_name)
    git("commit", "-m", commit_msg)
    git("push", "-u", "origin", branch_name, "--force")
    logger.info("Pushed %s bump to branch %s", bump_type, branch_name)

    pr_title = f"chore: bump version to {new_version}"
    pr_body = (
        f"Automated {bump_type} version bump from `{version}` to `{new_version}`.\n\n"
        "Includes `[skip ci]` in the commit message to prevent triggering a redundant release build upon merge."
    )

    gh(
        "pr",
        "create",
        "--base",
        "main",
        "--head",
        branch_name,
        "--title",
        pr_title,
        "--body",
        pr_body,
    )
    logger.info("Opened PR for %s", branch_name)

    # Attempt to enable auto-merge (non-fatal if auto-merge is disabled or rules require human approval)
    auto_merge = gh("pr", "merge", branch_name, "--auto", "--squash", "--delete-branch", check=False)
    if auto_merge.returncode == 0:
        logger.info("Enabled auto-merge for %s", branch_name)
    else:
        logger.warning("Could not enable auto-merge automatically; PR awaits manual review/merge.")


if __name__ == "__main__":
    main()
