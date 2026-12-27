#!/usr/bin/env python3
"""Package downloaded CI artifacts and attach them to the GitHub release for the tag."""

from __future__ import annotations

import os
import zipfile
from pathlib import Path

from common import fail, get_logger, run

logger = get_logger(__name__)


def main() -> None:
    """Zip each downloaded artifact directory and upload it to the tag release."""
    tag = os.environ.get("GITHUB_REF_NAME")
    token = os.environ.get("GH_TOKEN")
    if not tag:
        fail(logger, "GITHUB_REF_NAME is required")
    if not token:
        fail(logger, "GH_TOKEN is required")

    root = Path("release-assets")
    if not root.is_dir():
        fail(logger, "Release assets directory was not found")

    archives: list[str] = []
    for directory in sorted(p for p in root.iterdir() if p.is_dir()):
        archive = (root / f"{directory.name}.zip").resolve()
        with zipfile.ZipFile(archive, "w", compression=zipfile.ZIP_DEFLATED) as zf:
            for path in sorted(directory.rglob("*")):
                if path.is_file():
                    zf.write(path, path.relative_to(directory).as_posix())
        archives.append(str(archive))
        logger.info("Packaged %s", archive.name)

    if not archives:
        fail(logger, "No release artifacts were found")

    view = run(logger, "gh", "release", "view", tag, check=False)
    if view.returncode == 0:
        run(logger, "gh", "release", "upload", tag, *archives, "--clobber")
    else:
        run(logger, "gh", "release", "create", tag, *archives, "--verify-tag", "--generate-notes", "--title", tag)


if __name__ == "__main__":
    main()
