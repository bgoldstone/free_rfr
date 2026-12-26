#!/usr/bin/env python3
"""Bump pubspec version, commit, and create/push a tag after successful builds."""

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


def bump_version(version: str) -> str:
    """Increment patch and build numbers for a release tag."""
    major, minor, patch, build = parse_version(version)
    return f"{major}.{minor}.{patch + 1}+{build + 1}"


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


def main() -> None:
    """Bump version in pubspec.yaml, commit it, and tag/push the release."""
    ref = os.environ.get("GITHUB_REF", "")
    event = os.environ.get("GITHUB_EVENT_NAME", "")
    if ref != "refs/heads/main" or event != "push":
        logger.info("Skipping version bump for ref=%s event=%s", ref, event)
        return

    pubspec = Path("pubspec.yaml")
    if not pubspec.is_file():
        fail(logger, "pubspec.yaml was not found")

    content = pubspec.read_text(encoding="utf-8")
    data = yaml.safe_load(content) or {}
    version = str(data.get("version", "")).strip()
    if not version:
        fail(logger, "Version was not found in pubspec.yaml")

    new_version = bump_version(version)
    new_content = replace_version_line(content, new_version)
    pubspec.write_text(new_content, encoding="utf-8")
    logger.info("Bumped pubspec version from %s to %s", version, new_version)

    git("config", "user.name", "github-actions[bot]")
    git("config", "user.email", "41898282+github-actions[bot]@users.noreply.github.com")
    git("add", "pubspec.yaml")

    diff = git("diff", "--cached", "--quiet", check=False)
    if diff.returncode == 0:
        logger.info("No version change to commit")
        return

    tag = f"v{new_version}"
    existing = git("ls-remote", "--tags", "origin", f"refs/tags/{tag}", capture=True)
    if tag in (existing.stdout or ""):
        logger.info("Tag %s already exists, skipping", tag)
        return

    git("commit", "-m", f"Bump version to {new_version} [skip ci]")
    git("tag", "-a", tag, "-m", tag)
    git("push", "origin", "HEAD:main")
    git("push", "origin", tag)
    logger.info("Pushed commit and tag %s", tag)


if __name__ == "__main__":
    main()
