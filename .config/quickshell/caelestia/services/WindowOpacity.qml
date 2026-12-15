pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import Caelestia
import Caelestia.Config
import qs.services

Singleton {
    id: root

    property real opacity: 0.92

    Timer {
        id: pollTimer
        interval: 3000
        repeat: true
        running: true
        triggeredOnStart: true
        onTriggered: checkStatus()
    }

    Process {
        id: statusProc
        command: ["/home/darshan/.local/bin/window-opacity-control", "get"]
        running: false
        stdout: StdioCollector {
            onStreamFinished: {
                if (!setProc.running) {
                    const val = parseFloat(text.trim());
                    if (!isNaN(val) && val >= 0.2 && val <= 1.0) {
                        root.opacity = val;
                    }
                }
            }
        }
    }

    Process {
        id: setProc
        running: false
    }

    function checkStatus(): void {
        if (!statusProc.running && !setProc.running)
            statusProc.running = true;
    }

    function setOpacity(val: real): void {
        const clamped = Math.max(0.3, Math.min(1.0, Math.round(val * 100) / 100));
        root.opacity = clamped;
        setProc.command = ["/home/darshan/.local/bin/window-opacity-control", "set", clamped.toFixed(2)];
        setProc.running = true;
    }

    function increment(): void {
        setOpacity(root.opacity + 0.05);
    }

    function decrement(): void {
        setOpacity(root.opacity - 0.05);
    }
}
