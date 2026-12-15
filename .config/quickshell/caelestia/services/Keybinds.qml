pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    property var items: []

    function refresh(): void {
        if (!fetchProc.running)
            fetchProc.running = true;
    }

    Process {
        id: fetchProc

        command: ["/home/darshan/.config/hypr/scripts/show-keybindings.sh", "--json"]
        running: true
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    root.items = JSON.parse(text.trim());
                } catch (e) {}
            }
        }
    }
}
