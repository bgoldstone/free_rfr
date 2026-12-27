#!/usr/bin/env python3
"""Sign the built macOS app and verify the signature."""

from __future__ import annotations

import os
from pathlib import Path

from common import (
    cleanup_apple_keychain,
    fail,
    get_logger,
    import_apple_signing_certificate,
    require_env,
    require_runner_temp,
    run,
)

logger = get_logger(__name__)


def main() -> None:
    """Import macOS signing cert, codesign the app, and verify identity/signature."""
    env = require_env(logger, "MACOS_CERTIFICATE_BASE64", "MACOS_CERTIFICATE_PASSWORD", "MACOS_SIGNING_IDENTITY")
    allow_self_signed = os.environ.get("ALLOW_SELF_SIGNED_SIGNATURES", "true").lower() == "true"
    runner_temp = require_runner_temp(logger)

    keychain = runner_temp / "free-rfr-macos.keychain-db"
    certificate = runner_temp / "macos-signing.p12"

    try:
        import_apple_signing_certificate(
            logger,
            keychain,
            certificate,
            env["MACOS_CERTIFICATE_BASE64"],
            env["MACOS_CERTIFICATE_PASSWORD"],
        )

        apps = sorted(Path("build/macos/Build/Products/Release").glob("*.app"))
        if not apps:
            fail(logger, "macOS app was not found")
        app = apps[0]

        run(logger, "codesign", "--force", "--deep", "--options", "runtime",
            "--sign", env["MACOS_SIGNING_IDENTITY"], str(app))

        if allow_self_signed:
            display = run(logger, "codesign", "--display", "--verbose=4", str(app), capture=True, check=False)
            output = (display.stdout or "") + (display.stderr or "")
            signer = ""
            for line in output.splitlines():
                if line.startswith("Authority="):
                    signer = line.split("=", 1)[1].strip()
                    break
            if signer != env["MACOS_SIGNING_IDENTITY"]:
                fail(logger, "macOS app was signed with an unexpected identity")
            logger.info("macOS app signed by expected identity")
        else:
            run(logger, "codesign", "--verify", "--deep", "--strict", "--verbose=2", str(app))
            logger.info("macOS app signature verified")
    finally:
        cleanup_apple_keychain(keychain, certificate)


if __name__ == "__main__":
    main()
