#!/usr/bin/env python3
"""Sign Windows PE files with the supplied PFX and verify signer identity/status."""

from __future__ import annotations

import base64
import os
import subprocess
from pathlib import Path

from common import fail, get_logger, require_env, run

logger = get_logger(__name__)


def find_signtool() -> Path:
    """Locate the newest x64 signtool.exe in the Windows SDK."""
    candidates = list(Path(r"C:\Program Files (x86)\Windows Kits\10\bin").glob(r"*\x64\signtool.exe"))
    if not candidates:
        fail(logger, "signtool.exe was not found")
    return max(candidates)


def load_pfx_thumbprint(pfx_path: Path, password: str) -> str:
    """Return the PFX certificate thumbprint using cryptography."""
    try:
        from cryptography.hazmat.primitives.serialization import pkcs12
    except Exception as exc:  # pragma: no cover
        fail(logger, f"cryptography is required to inspect the PFX: {exc}")
        raise

    try:
        _key, cert, _additional = pkcs12.load_key_and_certificates(
            pfx_path.read_bytes(), password.encode("utf-8")
        )
    except Exception as exc:
        fail(logger, f"Failed to load PFX: {exc}")
        raise
    if cert is None:
        fail(logger, "PFX did not contain a certificate")
    return cert.fingerprint(cert.signature_hash_algorithm).hex().upper()


def authenticode_status(path: Path) -> tuple[str, str | None]:
    """Read Authenticode status/thumbprint via PowerShell's Get-AuthenticodeSignature."""
    script = (
        "$sig = Get-AuthenticodeSignature -LiteralPath $args[0]; "
        "$thumb = ''; if ($sig.SignerCertificate) { $thumb = $sig.SignerCertificate.Thumbprint }; "
        "Write-Output ($sig.Status.ToString() + '|' + $thumb)"
    )
    result = subprocess.run(
        ["powershell", "-NoProfile", "-Command", script, str(path)],
        text=True,
        capture_output=True,
    )
    if result.returncode != 0:
        output = (result.stdout or "") + (result.stderr or "")
        logger.error("%s", output.rstrip())
        fail(logger, f"Failed to read Authenticode signature: {path}")
    line = (result.stdout or "").strip().splitlines()[-1].strip()
    status, _, thumb = line.partition("|")
    return status, (thumb.upper() or None)


def main() -> None:
    """Sign Windows executables and verify thumbprint/signature status."""
    env = require_env(logger, "WINDOWS_PFX_BASE64", "WINDOWS_PFX_PASSWORD")
    allow_self_signed = os.environ.get("ALLOW_SELF_SIGNED_SIGNATURES", "true").lower() != "false"

    runner_temp = os.environ.get("RUNNER_TEMP")
    if not runner_temp:
        fail(logger, "RUNNER_TEMP is required")
    pfx = Path(runner_temp) / "free_rfr-signing.pfx"

    try:
        pfx.write_bytes(base64.b64decode(env["WINDOWS_PFX_BASE64"]))
        expected_thumbprint = load_pfx_thumbprint(pfx, env["WINDOWS_PFX_PASSWORD"])
        logger.info("Loaded signing certificate thumbprint")

        signtool = find_signtool()
        release_dir = Path("build/windows/x64/runner/Release")
        if not release_dir.is_dir():
            fail(logger, "Windows release directory was not found")
        files = sorted(
            p for p in release_dir.rglob("*") if p.is_file() and p.suffix.lower() in {".exe", ".dll"}
        )
        if not files:
            fail(logger, "No Windows executables were found")

        cmd = [
            str(signtool),
            "sign",
            "/fd",
            "SHA256",
            "/f",
            str(pfx),
            "/p",
            env["WINDOWS_PFX_PASSWORD"],
            *[str(p) for p in files],
        ]
        display = [str(signtool), "sign", "/fd", "SHA256", "/f", str(pfx), "/p", "***", *[str(p) for p in files]]
        run(logger, *cmd, display=display)

        for file in files:
            status, thumb = authenticode_status(file)
            if status in {"NotSigned", "HashMismatch"}:
                fail(logger, f"Windows signature is missing or invalid: {file} ({status})")
            if not thumb:
                fail(logger, f"Windows signer certificate is missing: {file}")
            if thumb.upper() != expected_thumbprint.upper():
                fail(logger, f"Windows artifact was signed with an unexpected certificate: {file}")
            if not allow_self_signed and status != "Valid":
                fail(logger, f"Windows signature chain is not trusted: {file} ({status})")
            logger.info("Verified %s (%s)", file.name, status)
    finally:
        if pfx.exists():
            pfx.unlink()


if __name__ == "__main__":
    main()
