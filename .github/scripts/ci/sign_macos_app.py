#!/usr/bin/env python3
"""Sign the built macOS app and verify the signature."""

from __future__ import annotations

import base64
import os
import secrets
import subprocess
from pathlib import Path

from common import fail, get_logger, require_env, run

logger = get_logger(__name__)


def decode_base64(data: str) -> bytes:
    """Decode base64-encoded secret material."""
    return base64.b64decode(data)


def main() -> None:
    """Import macOS signing cert, codesign the app, and verify identity/signature."""
    env = require_env(logger, "MACOS_CERTIFICATE_BASE64", "MACOS_CERTIFICATE_PASSWORD", "MACOS_SIGNING_IDENTITY")
    allow_self_signed = os.environ.get("ALLOW_SELF_SIGNED_SIGNATURES", "true").lower() == "true"
    runner_temp = os.environ.get("RUNNER_TEMP")
    if not runner_temp:
        fail(logger, "RUNNER_TEMP is required")

    keychain = Path(runner_temp) / "free-rfr-macos.keychain-db"
    certificate = Path(runner_temp) / "macos-signing.p12"
    keychain_password = secrets.token_hex(24)

    try:
        certificate.write_bytes(decode_base64(env["MACOS_CERTIFICATE_BASE64"]))
        run(logger, "security", "create-keychain", "-p", keychain_password, str(keychain))
        run(logger, "security", "set-keychain-settings", "-lut", "21600", str(keychain))
        run(logger, "security", "unlock-keychain", "-p", keychain_password, str(keychain))
        run(
            logger,
            "security",
            "import",
            str(certificate),
            "-k",
            str(keychain),
            "-P",
            env["MACOS_CERTIFICATE_PASSWORD"],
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
        subprocess.run(["security", "delete-keychain", str(keychain)], capture_output=True)
        if certificate.exists():
            certificate.unlink()


if __name__ == "__main__":
    main()
