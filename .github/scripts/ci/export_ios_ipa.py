#!/usr/bin/env python3
"""Import iOS signing material, export a signed IPA, and verify the embedded app."""

from __future__ import annotations

import os
import plistlib
import shutil
from pathlib import Path

from common import (
    cleanup_apple_keychain,
    decode_base64,
    fail,
    get_logger,
    import_apple_signing_certificate,
    require_env,
    require_runner_temp,
    run,
)

logger = get_logger(__name__)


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
    runner_temp = require_runner_temp(logger)

    keychain = runner_temp / "free-rfr-ios.keychain-db"
    certificate = runner_temp / "ios-signing.p12"
    profile = runner_temp / "free_rfr.mobileprovision"
    options = runner_temp / "ExportOptions.plist"
    extract_dir = runner_temp / "ios-ipa"

    try:
        import_apple_signing_certificate(
            logger,
            keychain,
            certificate,
            env["IOS_CERTIFICATE_BASE64"],
            env["IOS_CERTIFICATE_PASSWORD"],
        )
        profile.write_bytes(decode_base64(env["IOS_PROVISIONING_PROFILE_BASE64"]))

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
        cleanup_apple_keychain(keychain, certificate, profile, options)
        if extract_dir.exists():
            shutil.rmtree(extract_dir, ignore_errors=True)


if __name__ == "__main__":
    main()
