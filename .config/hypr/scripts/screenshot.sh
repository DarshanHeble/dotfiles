#!/usr/bin/env bash

# Ultra-fast Screenshot script for Niri & Hyprland
MODE="${1:-save}"

# 1. In Niri: Immediately delegate to Niri's built-in native GPU-accelerated screenshot UI
if [ -n "${NIRI_SOCKET}" ]; then
  case "${MODE}" in
    "screen")
      exec niri msg action screenshot-screen
      ;;
    "window")
      exec niri msg action screenshot-window
      ;;
    *)
      exec niri msg action screenshot
      ;;
  esac
fi

# 2. In Hyprland / generic Wayland:
SAVE_DIR="${HOME}/Pictures/Screenshots"

# Get window boxes for smart snapping if in Hyprland
BOXES=""
if [ -n "${HYPRLAND_INSTANCE_SIGNATURE}" ] && command -v hyprctl >/dev/null 2>&1; then
  BOXES="$(python3 -c '
import json, subprocess
try:
    clients = json.loads(subprocess.check_output(["hyprctl", "clients", "-j"], stderr=subprocess.DEVNULL))
    for c in clients:
        if c.get("mapped") and not c.get("hidden"):
            x, y = c.get("at", [0, 0])
            w, h = c.get("size", [0, 0])
            if w > 0 and h > 0:
                print(f"{x},{y} {w}x{h}")
except Exception:
    pass
' 2>/dev/null)"
fi

# Prompt region selection immediately
if [ -n "${BOXES}" ]; then
  GEOM="$(echo "${BOXES}" | slurp -d -b "#00000044" -c "#58a6ffcc" -B "#00000022" -w 2)"
else
  GEOM="$(slurp -d -b "#00000044" -c "#58a6ffcc" -w 2)"
fi

# Exit if cancelled
[ -z "${GEOM}" ] && exit 0

if [ "${MODE}" = "copy" ]; then
  grim -l 1 -g "${GEOM}" - | wl-copy --type image/png
  notify-send -a "Screenshot" "Screenshot Copied" "Captured to clipboard only"
else
  mkdir -p "${SAVE_DIR}"
  TIMESTAMP="$(date +'%Y-%m-%d_%H-%M-%S')"
  FILE="${SAVE_DIR}/screenshot_${TIMESTAMP}.png"
  grim -l 1 -g "${GEOM}" "${FILE}"
  wl-copy --type image/png < "${FILE}"
  notify-send -a "Screenshot" -i "${FILE}" "Screenshot Saved & Copied" "Saved to ${FILE} and copied to clipboard"
fi
