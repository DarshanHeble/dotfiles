pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    property bool panelOpen: false
    property string mode: "extend"
    property string arrangement: "right"
    property string main: "internal"
    property int extRefresh: 60
    property real scale: 1.0
    property bool hasExternal: false
    property string internalName: "eDP-1"
    property string externalName: ""
    property bool busy: false

    readonly property string scriptPath: "/home/darshan/.local/bin/display-launcher"

    function togglePanel(): void {
        panelOpen = !panelOpen;
        if (panelOpen)
            refresh();
    }

    function refresh(): void {
        if (!statusProc.running)
            statusProc.running = true;
    }

    function setMode(targetMode: string): void {
        if (busy)
            return;
        busy = true;
        actionProc.command = targetMode === "extend"
            ? [scriptPath, "extend", arrangement]
            : [scriptPath, targetMode];
        actionProc.running = true;
    }

    function setArrangement(pos: string): void {
        if (busy)
            return;
        busy = true;
        actionProc.command = [scriptPath, pos];
        actionProc.running = true;
    }

    function setMain(target: string): void {
        if (busy)
            return;
        busy = true;
        actionProc.command = [scriptPath, "main", target];
        actionProc.running = true;
    }

    function setRefreshRate(hz: int): void {
        if (busy)
            return;
        busy = true;
        actionProc.command = [scriptPath, "rate", String(hz)];
        actionProc.running = true;
    }

    function setScale(s: real): void {
        if (busy)
            return;
        busy = true;
        actionProc.command = [scriptPath, "scale", String(s)];
        actionProc.running = true;
    }

    function openSettings(): void {
        guiProc.running = true;
    }

    Process {
        id: statusProc

        command: [root.scriptPath, "status"]
        running: false

        stdout: StdioCollector {
            onStreamFinished: {
                const raw = text.trim();
                if (!raw)
                    return;
                try {
                    const data = JSON.parse(raw);
                    root.mode = data.mode ?? "extend";
                    root.arrangement = data.arrangement ?? "right";
                    root.main = data.main ?? "internal";
                    root.extRefresh = data.extRefresh ?? 60;
                    root.scale = data.scale ?? 1.0;
                    root.hasExternal = !!data.hasExternal;
                    root.internalName = data.internal || "eDP-1";
                    root.externalName = data.external || "";
                } catch (e) {
                    console.warn("Display: failed to parse status:", e);
                }
            }
        }
    }

    Process {
        id: actionProc

        running: false
        onExited: {
            root.busy = false;
            root.refresh();
        }
    }

    Process {
        id: guiProc

        command: [root.scriptPath, "gui"]
        running: false
    }
}
