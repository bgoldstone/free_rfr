#!/usr/bin/env python3
"""Read app version from pubspec.yaml and export artifact tags to GITHUB_ENV."""

from __future__ import annotations

import os
from pathlib import Path

import yaml

from common import fail, get_logger

logger = get_logger(__name__)

PLATFORMS = ("ANDROID", "LINUX", "WINDOWS", "IOS", "MACOS")


def main() -> None:
    """Parse pubspec version and append APP_VERSION/artifact tags to GITHUB_ENV."""
    pubspec = Path("pubspec.yaml")
    if not pubspec.is_file():
        fail(logger, "pubspec.yaml was not found")

    data = yaml.safe_load(pubspec.read_text(encoding="utf-8")) or {}
    version = str(data.get("version", "")).strip()
    if not version:
        fail(logger, "Version was not found in pubspec.yaml")

    # Basic semver/build validation (same as before).
    import re

    if not re.fullmatch(r"\d+\.\d+\.\d+(\+\d+)?", version):
        fail(logger, f"Invalid version in pubspec.yaml: {version}")

    github_env = os.environ.get("GITHUB_ENV")
    if not github_env:
        fail(logger, "GITHUB_ENV is required")

    artifact_version = version
    if os.environ.get("IS_RELEASE", "false").lower() != "true":
        artifact_version = f"{version}-snapshot"

    lines = [f"APP_VERSION={version}"]
    for platform in PLATFORMS:
        lines.append(f"{platform}_ARTIFACT_VERSION={artifact_version}")

    with open(github_env, "a", encoding="utf-8", newline="\n") as handle:
        handle.write("\n".join(lines) + "\n")
    logger.info("Exported APP_VERSION=%s artifact_version=%s", version, artifact_version)


if __name__ == "__main__":
    main()
