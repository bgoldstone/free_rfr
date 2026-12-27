#!/usr/bin/env python3
"""Verify the AAB and APK were signed by the configured Android upload key."""

from __future__ import annotations

import os
import re
from pathlib import Path

from common import fail, get_logger, require_env, run

logger = get_logger(__name__)

SHA256_PREFIX = "SHA256:"
APKSIGNER_NAMES = ("apksigner", "apksigner.bat")


def normalize(value: str) -> str:
    """Normalize a certificate fingerprint for comparison."""
    return value.replace(":", "").upper().strip()


def find_one(root: Path, pattern: str) -> Path | None:
    """Return the first matching file under root or None."""
    if not root.is_dir():
        return None
    matches = sorted(root.glob(pattern))
    return matches[0] if matches else None


def expected_fingerprint(keystore: Path, storepass: str, alias: str) -> str:
    """Read the expected SHA-256 fingerprint from the keystore."""
    args = [
        "keytool",
        "-list",
        "-v",
        "-keystore",
        str(keystore),
        "-storepass",
        storepass,
        "-alias",
        alias,
    ]
    display = [*args[:6], "***", *args[7:]]
    result = run(logger, *args, capture=True, display=display)
    for line in (result.stdout + result.stderr).splitlines():
        if SHA256_PREFIX in line:
            return normalize(line.split(SHA256_PREFIX, 1)[1])
    fail(logger, "Expected certificate SHA256 fingerprint was not found")
    return ""


def aab_fingerprint(aab: Path) -> str:
    """Read the SHA-256 fingerprint from the signed AAB."""
    result = run(logger, "keytool", "-printcert", "-jarfile", str(aab), capture=True)
    for line in (result.stdout + result.stderr).splitlines():
        if SHA256_PREFIX in line:
            return normalize(line.split(SHA256_PREFIX, 1)[1])
    fail(logger, "AAB certificate SHA256 fingerprint was not found")
    return ""


def find_apksigner(sdk_root: str) -> Path:
    """Locate apksigner in the Android SDK build-tools."""
    build_tools = Path(sdk_root) / "build-tools"
    candidates = sorted(build_tools.rglob("apksigner*")) if build_tools.is_dir() else []
    apksigner = next((p for p in reversed(candidates) if p.is_file() and p.name in APKSIGNER_NAMES), None)
    if apksigner is None:
        fail(logger, "apksigner was not found in the Android SDK")
    return apksigner  # type: ignore[return-value]


def apk_fingerprint(apksigner: Path, apk: Path) -> str:
    """Read the SHA-256 digest from the signed APK."""
    result = run(logger, str(apksigner), "verify", "--print-certs", str(apk), capture=True)
    logger.info("%s", (result.stdout + result.stderr).rstrip())
    for line in (result.stdout + result.stderr).splitlines():
        if "SHA-256 digest" in line:
            return normalize(line.rsplit(None, 1)[-1])
    fail(logger, "APK certificate SHA-256 digest was not found")
    return ""


def require_artifacts() -> tuple[Path, Path]:
    """Locate the signed AAB and APK outputs."""
    aab = find_one(Path("build/app/outputs/bundle/release"), "*.aab")
    apk = find_one(Path("build/app/outputs/flutter-apk"), "*.apk")
    if aab is None or apk is None:
        fail(logger, "Signed Android artifacts were not found")
    return aab, apk  # type: ignore[return-value]


def main() -> None:
    """Verify Android AAB/APK signatures match the expected upload key."""
    env = require_env(logger, "ANDROID_KEYSTORE_PASSWORD", "ANDROID_KEY_ALIAS")
    runner_temp = os.environ.get("RUNNER_TEMP")
    if not runner_temp:
        fail(logger, "RUNNER_TEMP is required")

    sdk_root = os.environ.get("ANDROID_HOME") or os.environ.get("ANDROID_SDK_ROOT")
    if not sdk_root:
        fail(logger, "Android SDK path is not available")

    keystore = Path(runner_temp) / "free_rfr-upload.jks"
    aab, apk = require_artifacts()
    apksigner = find_apksigner(sdk_root)

    expected = expected_fingerprint(keystore, env["ANDROID_KEYSTORE_PASSWORD"], env["ANDROID_KEY_ALIAS"])
    aab_cert = aab_fingerprint(aab)
    run(logger, "jarsigner", "-verify", str(aab))
    apk_cert = apk_fingerprint(apksigner, apk)

    if not expected or expected != aab_cert or expected != apk_cert:
        fail(logger, "Android artifacts were not signed with the expected certificate")
    logger.info("Android artifact signatures match expected certificate")


if __name__ == "__main__":
    main()
