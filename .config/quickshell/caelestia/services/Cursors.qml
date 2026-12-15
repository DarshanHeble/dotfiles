pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    property string current: "Adwaita"
    property int size: 24
    property var themes: []

    function refresh(): void {
        if (!listProc.running)
            listProc.running = true;
    }

    function setTheme(theme: string): void {
        setProc.command = ["/home/darshan/.local/bin/cursor-ctl", "set", theme];
        setProc.running = true;
    }

    Process {
        id: listProc

        command: ["/home/darshan/.local/bin/cursor-ctl", "list"]
        running: true
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const data = JSON.parse(text.trim());
                    root.current = data.current || "Adwaita";
                    root.size = data.size || 24;
                    root.themes = data.themes || [];
                } catch (e) {}
            }
        }
    }

    Process {
        id: setProc

        running: false
        onExited: root.refresh()
    }
}
