#!/usr/bin/env python3
"""Materialize the Android upload keystore and write android/key.properties for Gradle."""

from __future__ import annotations

import base64
import os
from pathlib import Path

from common import fail, get_logger, require_env

logger = get_logger(__name__)


def escape(value: str) -> str:
    """Escape a value for Java properties."""
    return value.replace("\\", "\\\\").replace(":", "\\:")


def main() -> None:
    """Decode the Android keystore and write Gradle signing properties."""
    env = require_env(
        logger,
        "ANDROID_KEYSTORE_BASE64",
        "ANDROID_KEYSTORE_PASSWORD",
        "ANDROID_KEY_PASSWORD",
        "ANDROID_KEY_ALIAS",
    )
    runner_temp = os.environ.get("RUNNER_TEMP")
    if not runner_temp:
        fail(logger, "RUNNER_TEMP is required")

    keystore = Path(runner_temp) / "free_rfr-upload.jks"
    keystore.write_bytes(base64.b64decode(env["ANDROID_KEYSTORE_BASE64"]))
    os.chmod(keystore, 0o600)
    logger.info("Wrote keystore to %s", keystore)

    lines = [
        f"storePassword={escape(env['ANDROID_KEYSTORE_PASSWORD'])}",
        f"keyPassword={escape(env['ANDROID_KEY_PASSWORD'])}",
        f"keyAlias={escape(env['ANDROID_KEY_ALIAS'])}",
        f"storeFile={escape(str(keystore))}",
    ]
    key_props = Path("android/key.properties")
    key_props.write_text("\n".join(lines) + "\n", encoding="utf-8")
    os.chmod(key_props, 0o600)
    logger.info("Wrote %s", key_props)


if __name__ == "__main__":
    main()
