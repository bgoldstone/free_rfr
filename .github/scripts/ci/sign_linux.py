#!/usr/bin/env python3
"""Create and verify a detached GPG signature for the Linux release archive."""

from __future__ import annotations

import base64
import os
import tarfile
from pathlib import Path

from common import fail, get_logger, require_env, run

logger = get_logger(__name__)


def main() -> None:
    """Package the Linux bundle, sign it with GPG, and verify the signature."""
    env = require_env(logger, "GPG_PRIVATE_KEY_BASE64", "GPG_PASSPHRASE")
    runner_temp = os.environ.get("RUNNER_TEMP")
    artifact_version = os.environ.get("LINUX_ARTIFACT_VERSION")
    if not runner_temp:
        fail(logger, "RUNNER_TEMP is required")
    if not artifact_version:
        fail(logger, "LINUX_ARTIFACT_VERSION is required")

    key_bytes = base64.b64decode(env["GPG_PRIVATE_KEY_BASE64"])
    run(logger, "gpg", "--batch", "--import", input_bytes=key_bytes)

    archive = Path(runner_temp) / f"free_rfr-linux-{artifact_version}.tar.gz"
    signature = Path(f"{archive}.asc")
    bundle = Path("build/linux/x64/release/bundle")
    if not bundle.is_dir():
        fail(logger, "Linux bundle was not found")

    with tarfile.open(archive, "w:gz") as tar:
        tar.add(bundle, arcname="bundle")
    logger.info("Created archive %s", archive)

    run(
        logger,
        "gpg",
        "--batch",
        "--yes",
        "--pinentry-mode",
        "loopback",
        "--passphrase-fd",
        "0",
        "--armor",
        "--detach-sign",
        "--output",
        str(signature),
        str(archive),
        input_bytes=(env["GPG_PASSPHRASE"] + "\n").encode("utf-8"),
    )
    run(logger, "gpg", "--verify", str(signature), str(archive))

    dest_dir = Path("build/linux/x64/release")
    dest_dir.mkdir(parents=True, exist_ok=True)
    archive.replace(dest_dir / archive.name)
    signature.replace(dest_dir / signature.name)
    logger.info("Moved signed archive and signature to %s", dest_dir)


if __name__ == "__main__":
    main()
