#!/usr/bin/env python3
"""Watch Noctalia logs and keep SDDM win11 wallpaper synced."""

import os
import re
import signal
import subprocess
import sys

SYNC_SCRIPT = os.path.expanduser("~/.local/bin/sync-noctalia-sddm.sh")
LOG_FILE = os.path.expanduser("~/.cache/noctalia/noctalia.log")
WALLPAPER_RE = re.compile(r"\[wallpaper\] (?:changing|creating)")


def run_sync(force: bool = False) -> None:
    cmd = [SYNC_SCRIPT, "--force"] if force else [SYNC_SCRIPT]
    subprocess.run(cmd, check=False)


def main() -> int:
    os.makedirs(os.path.dirname(LOG_FILE), exist_ok=True)
    proc = subprocess.Popen(
        ["tail", "-n", "0", "-F", LOG_FILE],
        stdout=subprocess.PIPE,
        stderr=subprocess.DEVNULL,
        text=True,
        bufsize=1,
    )

    stop_requested = False

    def handle_signal(_signum: int, _frame: object) -> None:
        nonlocal stop_requested
        stop_requested = True
        if proc.poll() is None:
            proc.terminate()

    signal.signal(signal.SIGTERM, handle_signal)
    signal.signal(signal.SIGINT, handle_signal)

    run_sync(force=True)

    try:
        assert proc.stdout is not None
        for line in proc.stdout:
            if stop_requested:
                break
            if WALLPAPER_RE.search(line):
                run_sync(force=False)
    finally:
        if proc.poll() is None:
            proc.terminate()
            try:
                proc.wait(timeout=3)
            except subprocess.TimeoutExpired:
                proc.kill()

    return 0 if stop_requested else 1


if __name__ == "__main__":
    sys.exit(main())
