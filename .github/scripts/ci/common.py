"""Shared helpers for CI scripts."""

from __future__ import annotations

import base64
import logging
import os
import secrets
import subprocess
import sys
from pathlib import Path
from typing import Sequence


def get_logger(name: str) -> logging.Logger:
    """Configure and return a module logger."""
    logging.basicConfig(level=logging.INFO, format="%(levelname)s: %(message)s", stream=sys.stdout)
    return logging.getLogger(name)


def fail(logger: logging.Logger, message: str) -> "None":
    """Log a GitHub Actions error annotation and exit."""
    logger.error("::error::%s", message)
    raise SystemExit(1)


def require_env(logger: logging.Logger, *names: str) -> dict[str, str]:
    """Return required environment variables or fail with a clear error."""
    values: dict[str, str] = {}
    for name in names:
        value = os.environ.get(name, "")
        if not value:
            fail(logger, f"Missing required secret: {name}")
        values[name] = value
    return values


def run(
    logger: logging.Logger,
    *args: str,
    check: bool = True,
    capture: bool = False,
    text: bool = True,
    input_bytes: bytes | None = None,
    env: dict[str, str] | None = None,
    display: Sequence[str] | None = None,
) -> subprocess.CompletedProcess:
    """Run a command, logging it, and fail on non-zero exit when requested."""
    shown = display if display is not None else args
    logger.info("Running: %s", " ".join(shown))
    result = subprocess.run(list(args), text=text, capture_output=capture, input=input_bytes, env=env)
    if check and result.returncode != 0:
        if capture:
            output = (result.stdout or "") + (result.stderr or "")
            if output:
                logger.error("%s", output.rstrip())
        fail(logger, f"Command failed: {' '.join(shown)}")
    return result


def decode_base64(data: str) -> bytes:
    """Decode base64-encoded secret material."""
    return base64.b64decode(data)


def require_runner_temp(logger: logging.Logger) -> Path:
    """Return RUNNER_TEMP or fail with a clear error."""
    value = os.environ.get("RUNNER_TEMP")
    if not value:
        fail(logger, "RUNNER_TEMP is required")
    return Path(value)


def import_apple_signing_certificate(
    logger: logging.Logger,
    keychain: Path,
    certificate: Path,
    certificate_base64: str,
    certificate_password: str,
) -> None:
    """Import a signing certificate into a temporary macOS keychain."""
    keychain_password = secrets.token_hex(24)
    certificate.write_bytes(decode_base64(certificate_base64))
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
        certificate_password,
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
    keychains = [entry.strip().strip('"') for entry in (existing.stdout or "").replace("\n", " ").split() if entry.strip()]
    run(logger, "security", "list-keychains", "-d", "user", "-s", str(keychain), *keychains)


def cleanup_apple_keychain(keychain: Path, *files: Path) -> None:
    """Delete a temporary keychain and signing files."""
    subprocess.run(["security", "delete-keychain", str(keychain)], capture_output=True)
    for path in files:
        if path.exists():
            path.unlink()
