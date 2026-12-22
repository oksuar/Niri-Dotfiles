#!/usr/bin/env bash
set -u

FORCE=0
if [ "${1:-}" = "--force" ]; then
    FORCE=1
fi

resolve_wallpaper() {
    local log_file candidate
    while IFS= read -r log_file; do
        candidate=$(grep -E "\[wallpaper\] (changing|creating)" "$log_file" 2>/dev/null | tail -n1 | sed -E "s/.*(→ |path=)//")
        if [ -n "$candidate" ] && [ -f "$candidate" ]; then
            printf '%s' "$candidate"
            return 0
        fi
    done < <(command ls -t "$HOME/.cache/noctalia/noctalia.log"* 2>/dev/null)

    python3 - "$HOME/.local/state/noctalia/settings.toml" <<'PYEOF' 2>/dev/null
import os
import sys
import tomllib

path = sys.argv[1]
if not os.path.isfile(path):
    sys.exit(1)

with open(path, "rb") as f:
    data = tomllib.load(f)

wp = data.get("wallpaper", {})
candidates = []
monitors = wp.get("monitors", {})
if isinstance(monitors, dict):
    for mon in monitors.values():
        if isinstance(mon, dict) and isinstance(mon.get("path"), str):
            candidates.append(mon["path"])
for key in ("last", "default"):
    section = wp.get(key, {})
    if isinstance(section, dict) and isinstance(section.get("path"), str):
        candidates.append(section["path"])

for c in candidates:
    if os.path.isfile(c):
        print(c, end="")
        sys.exit(0)
sys.exit(1)
PYEOF
}

WALL=$(resolve_wallpaper)
[ -f "${WALL:-}" ] || exit 1

THEME_CONF="/usr/share/sddm/themes/win11/theme.conf"
STATE_FILE="$HOME/.cache/noctalia/last-sddm-wallpaper"
TARGET_WALL="/usr/share/sddm/themes/win11/images/wallpaper.png"
if [ "$FORCE" -eq 0 ] && [ -s "$TARGET_WALL" ] && [ -f "$STATE_FILE" ] && [ "$(cat "$STATE_FILE")" = "$WALL" ]; then
    exit 0
fi

TMP_PNG=$(mktemp /tmp/sddm-wall-XXXXXX.png)
if magick -limit memory 128MiB -limit map 256MiB "$WALL" -resize '1920x1080>' "$TMP_PNG" && \
   sudo -n /usr/bin/cp -f "$TMP_PNG" "$TARGET_WALL" 2>/dev/null; then
    printf '%s' "$WALL" > "$STATE_FILE"
    rm -f "$TMP_PNG"
    exit 0
fi
rm -f "$TMP_PNG"
exit 1
