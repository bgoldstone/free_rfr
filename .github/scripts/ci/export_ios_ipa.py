#!/usr/bin/env python3
"""Import iOS signing material, export a signed IPA, and verify the embedded app."""

from __future__ import annotations

import base64
import os
import plistlib
import secrets
import shutil
import subprocess
from pathlib import Path

from common import fail, get_logger, require_env, run

logger = get_logger(__name__)


def decode_base64(data: str) -> bytes:
    """Decode base64-encoded secret material."""
    return base64.b64decode(data)


def main() -> None:
    """Import iOS signing assets, export a signed IPA, and verify the app signature."""
    env = require_env(
        logger,
        "IOS_CERTIFICATE_BASE64",
        "IOS_CERTIFICATE_PASSWORD",
        "IOS_PROVISIONING_PROFILE_BASE64",
        "IOS_PROVISIONING_PROFILE_NAME",
        "IOS_TEAM_ID",
    )
    allow_self_signed = os.environ.get("ALLOW_SELF_SIGNED_SIGNATURES", "true").lower() == "true"
    export_method = os.environ.get("IOS_EXPORT_METHOD", "app-store")
    runner_temp = os.environ.get("RUNNER_TEMP")
    if not runner_temp:
        fail(logger, "RUNNER_TEMP is required")

    keychain = Path(runner_temp) / "free-rfr-ios.keychain-db"
    certificate = Path(runner_temp) / "ios-signing.p12"
    profile = Path(runner_temp) / "free_rfr.mobileprovision"
    options = Path(runner_temp) / "ExportOptions.plist"
    extract_dir = Path(runner_temp) / "ios-ipa"
    keychain_password = secrets.token_hex(24)

    try:
        certificate.write_bytes(decode_base64(env["IOS_CERTIFICATE_BASE64"]))
        profile.write_bytes(decode_base64(env["IOS_PROVISIONING_PROFILE_BASE64"]))

        run(logger, "security", "create-keychain", "-p", keychain_password, str(keychain))
        run(logger, "security", "unlock-keychain", "-p", keychain_password, str(keychain))
        run(
            logger,
            "security",
            "import",
            str(certificate),
            "-k",
            str(keychain),
            "-P",
            env["IOS_CERTIFICATE_PASSWORD"],
            "-T",
            "/usr/bin/codesign",
        )
        run(
            logger,
            "security",
            "set-key-partition-list",
            "-S",
            "apple-tool:,apple:,codesign:",
            "-s",
            "-k",
            keychain_password,
            str(keychain),
            capture=True,
        )
        existing = run(logger, "security", "list-keychains", "-d", "user", capture=True)
        keychains = [k.strip().strip('"') for k in existing.stdout.replace("\n", " ").split() if k.strip()]
        run(logger, "security", "list-keychains", "-d", "user", "-s", str(keychain), *keychains)

        profiles_dir = Path.home() / "Library/MobileDevice/Provisioning Profiles"
        profiles_dir.mkdir(parents=True, exist_ok=True)
        shutil.copy2(profile, profiles_dir / "free_rfr.mobileprovision")
        logger.info("Installed provisioning profile")

        options_data = {
            "method": export_method,
            "teamID": env["IOS_TEAM_ID"],
            "signingStyle": "manual",
            "provisioningProfiles": {
                "com.github.bgoldstone.free_rfr": env["IOS_PROVISIONING_PROFILE_NAME"]
            },
        }
        with options.open("wb") as handle:
            plistlib.dump(options_data, handle)

        run(logger, "flutter", "build", "ipa", "--release", "--no-codesign")
        run(
            logger,
            "xcodebuild",
            "-exportArchive",
            "-archivePath",
            "build/ios/archive/Runner.xcarchive",
            "-exportOptionsPlist",
            str(options),
            "-exportPath",
            "build/ios/ipa",
        )

        ipa_candidates = sorted(Path("build/ios/ipa").rglob("*.ipa"))
        if not ipa_candidates:
            fail(logger, "Signed IPA was not found")
        ipa = ipa_candidates[0]
        logger.info("Found IPA %s", ipa)

        if extract_dir.exists():
            shutil.rmtree(extract_dir)
        extract_dir.mkdir(parents=True, exist_ok=True)
        shutil.unpack_archive(str(ipa), str(extract_dir), "zip")

        app_candidates = sorted((extract_dir / "Payload").glob("*.app"))
        if not app_candidates:
            fail(logger, "Signed app was not found in IPA")
        app = app_candidates[0]

        codesign_args = (
            ["codesign", "--display", "--verbose=2", str(app)]
            if allow_self_signed
            else ["codesign", "--verify", "--deep", "--strict", "--verbose=2", str(app)]
        )
        run(logger, *codesign_args)
        logger.info("iOS app signature checked")
    finally:
        subprocess.run(["security", "delete-keychain", str(keychain)], capture_output=True)
        for path in (certificate, profile, options):
            if path.exists():
                path.unlink()
        if extract_dir.exists():
            shutil.rmtree(extract_dir, ignore_errors=True)


if __name__ == "__main__":
    main()
