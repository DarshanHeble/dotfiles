import os
import json
import subprocess
import sys
from concurrent.futures import ThreadPoolExecutor

def get_boxes():
    boxes = []
    monitors = []

    # Check Hyprland first if running under Hyprland
    if os.environ.get("HYPRLAND_INSTANCE_SIGNATURE"):
        try:
            clients = json.loads(subprocess.check_output(["hyprctl", "clients", "-j"], stderr=subprocess.DEVNULL))
            monitors = json.loads(subprocess.check_output(["hyprctl", "monitors", "-j"], stderr=subprocess.DEVNULL))
            active_ws = {m.get("activeWorkspace", {}).get("id") for m in monitors}
            for c in clients:
                ws_id = c.get("workspace", {}).get("id")
                if ws_id in active_ws and not c.get("hidden", False) and c.get("mapped", True):
                    x, y = c["at"]
                    w, h = c["size"]
                    if w > 0 and h > 0:
                        boxes.append(f"{x},{y} {w}x{h}")
        except Exception:
            monitors = []
    elif os.environ.get("NIRI_SOCKET"):
        # Running under niri
        try:
            windows = json.loads(subprocess.check_output(["niri", "msg", "-j", "windows"], stderr=subprocess.DEVNULL))
            monitors_raw = json.loads(subprocess.check_output(["niri", "msg", "-j", "outputs"], stderr=subprocess.DEVNULL))
            for name, mdata in monitors_raw.items():
                modes = mdata.get("modes", [])
                curr_idx = mdata.get("current_mode", 0)
                curr_mode = modes[curr_idx] if curr_idx < len(modes) else {}
                scale = mdata.get("scale", 1.0)
                logical = mdata.get("logical", {})
                w = logical.get("width") or int(curr_mode.get("width", 1920) / scale)
                h = logical.get("height") or int(curr_mode.get("height", 1080) / scale)
                x = logical.get("x", 0)
                y = logical.get("y", 0)
                monitors.append({"x": x, "y": y, "width": w, "height": h, "focused": mdata.get("is_focused", False)})

            for w in windows:
                layout = w.get("layout", {})
                tile_pos = layout.get("tile_pos_in_workspace_view")
                win_size = layout.get("window_size") or layout.get("tile_size")
                if tile_pos and win_size:
                    boxes.append(f"{tile_pos[0]},{tile_pos[1]} {win_size[0]}x{win_size[1]}")
        except Exception:
            monitors = []

    # Check open Caelestia shell panels/drawers concurrently
    primary_mon = next((m for m in monitors if m.get("focused")), monitors[0] if monitors else {})
    mon_w = primary_mon.get("width", 1920)
    mon_h = primary_mon.get("height", 1080)
    mon_x = primary_mon.get("x", 0)
    mon_y = primary_mon.get("y", 0)

    drawers = {
        "sidebar": (mon_x + mon_w - 400, mon_y, 400, mon_h),
        "utilities": (mon_x + mon_w - 380, mon_y, 380, mon_h),
        "dashboard": (mon_x + (mon_w - 820) // 2, mon_y + (mon_h - 600) // 2, 820, 600),
        "launcher": (mon_x + (mon_w - 640) // 2, mon_y + mon_h - 560, 640, 500),
        "customlauncher": (mon_x + (mon_w - 640) // 2, mon_y + mon_h - 560, 640, 500),
        "clipboard": (mon_x + (mon_w - 640) // 2, mon_y + mon_h - 560, 640, 500),
        "session": (mon_x + (mon_w - 500) // 2, mon_y + (mon_h - 220) // 2, 500, 220),
    }

    def check_drawer(item):
        name, rect = item
        try:
            res = subprocess.check_output(
                ["caelestia", "shell", "drawers", "isOpen", name],
                stderr=subprocess.DEVNULL,
                timeout=0.3
            ).decode().strip()
            if res == "1" or res.lower() == "true":
                return f"{rect[0]},{rect[1]} {rect[2]}x{rect[3]}"
        except Exception:
            pass
        return None

    try:
        with ThreadPoolExecutor(max_workers=len(drawers)) as executor:
            for result in executor.map(check_drawer, drawers.items()):
                if result:
                    boxes.append(result)
    except Exception:
        pass

    # Full monitors
    for m in monitors:
        x, y = m.get("x", 0), m.get("y", 0)
        w, h = m.get("width", 0), m.get("height", 0)
        if w > 0 and h > 0:
            boxes.append(f"{x},{y} {w}x{h}")

    return boxes

if __name__ == "__main__":
    boxes = get_boxes()
    if boxes:
        print("\n".join(boxes))
