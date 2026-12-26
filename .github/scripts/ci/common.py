"""Shared helpers for CI scripts."""

from __future__ import annotations

import logging
import os
import subprocess
import sys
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
