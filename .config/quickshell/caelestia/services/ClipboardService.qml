pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import Caelestia
import qs.services

Singleton {
    id: root

    property var clips: []
    property bool loading: false
    property string previewId: ""
    property string fullTextPreview: ""

    function refresh(): void {
        fetchProc.running = true;
    }

    function loadFullText(id: string): void {
        if (!id || id === previewId)
            return;
        previewId = id;
        fullTextPreview = "";
        previewProc.command = ["/home/darshan/.local/bin/caelestia-clip", "get", id];
        previewProc.running = true;
    }

    function paste(id: string): void {
        Quickshell.execDetached(["/home/darshan/.local/bin/caelestia-clip", "paste", id]);
    }

    function remove(id: string): void {
        root.clips = root.clips.filter(c => c.id !== id);
        if (root.previewId === id) {
            root.previewId = "";
            root.fullTextPreview = "";
        }
        deleteProc.command = ["/home/darshan/.local/bin/caelestia-clip", "delete", id];
        deleteProc.running = true;
    }

    function clearAll(): void {
        root.clips = [];
        root.previewId = "";
        root.fullTextPreview = "";
        clearProc.running = true;
    }

    Process {
        id: previewProc
        running: false
        stdout: StdioCollector {
            onStreamFinished: root.fullTextPreview = text
        }
    }

    Process {
        id: clearProc
        command: ["/home/darshan/.local/bin/caelestia-clip", "clear"]
        running: false
        onExited: root.refresh()
    }

    Process {
        id: deleteProc
        running: false
        onExited: root.refresh()
    }

    Process {
        id: fetchProc

        command: ["/home/darshan/.local/bin/caelestia-clip", "list"]
        stdout: StdioCollector {
            onStreamFinished: {
                console.log("ClipboardService: fetchProc onStreamFinished, length:", text.length);
                try {
                    root.clips = JSON.parse(text.trim());
                    console.log("ClipboardService: parsed clips count:", root.clips.length);
                } catch (e) {
                    console.error("Failed to parse clips JSON:", e);
                }
            }
        }
    }

    Component.onCompleted: {
        refresh();
    }
}
