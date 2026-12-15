pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import Caelestia
import qs.components
import qs.services

Singleton {
    id: root

    property ShellRoot shellRoot
    property string niriFocusedOutput: ""
    property string launcherInitialSearch: ""
    property bool audioPanelOpen: false
    property bool btPanelOpen: false
    property var seenNiriWindows: ({})

    function anySidebarOpen(): bool {
        return states.instances.some(s => s.sidebar);
    }

    function forScreen(screen: ShellScreen): ScreenState {
        for (const s of states.instances)
            if (s.modelData === screen)
                return s;
        return null;
    }

    function forActive(): ScreenState {
        const mon = Hypr.focusedMonitor;
        if (mon) {
            for (const s of states.instances)
                if (Hypr.monitorFor(s.modelData) === mon)
                    return s;
        }
        if (niriFocusedOutput.length > 0) {
            for (const s of states.instances)
                if (s.modelData?.name === niriFocusedOutput)
                    return s;
        }
        if (states.instances.length > 0)
            return states.instances[0];
        return null;
    }

    function componentsFor(screen: ShellScreen): Components {
        for (const c of components.instances)
            if (c.modelData === screen)
                return c;
        return null;
    }

    function componentsForActive(): Components {
        const mon = Hypr.focusedMonitor;
        if (mon) {
            for (const c of components.instances)
                if (Hypr.monitorFor(c.modelData) === mon)
                    return c;
        }
        if (niriFocusedOutput.length > 0) {
            for (const c of components.instances)
                if (c.modelData?.name === niriFocusedOutput)
                    return c;
        }
        if (components.instances.length > 0)
            return components.instances[0];
        return null;
    }

    Process {
        id: niriFocusedProc

        command: ["niri", "msg", "-j", "focused-output"]
        running: true
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const out = JSON.parse(text.trim());
                    if (out?.name)
                        root.niriFocusedOutput = out.name;
                } catch (e) {}
            }
        }
    }

    Process {
        id: niriEventProc

        command: ["niri", "msg", "--json", "event-stream"]
        running: true
        stdout: SplitParser {
            onRead: line => {
                if (line.includes("WindowsChanged")) {
                    try {
                        const ev = JSON.parse(line);
                        for (const w of (ev.WindowsChanged?.windows ?? []))
                            root.seenNiriWindows[w.id] = true;
                    } catch (e) {}
                } else if (line.includes("WindowOpenedOrChanged")) {
                    try {
                        const ev = JSON.parse(line);
                        const w = ev.WindowOpenedOrChanged?.window;
                        if (w && !root.seenNiriWindows[w.id]) {
                            root.seenNiriWindows[w.id] = true;
                            const app = (w.app_id || "").toLowerCase();
                            if (/^(chromium|google-chrome|firefox|brave-browser|zapfast)$/.test(app)) {
                                Quickshell.execDetached(["niri", "msg", "action", "move-window-to-workspace", "--window-id", String(w.id), "--focus", "false", "1"]);
                            } else if (app === "foot-tmux") {
                                Quickshell.execDetached(["niri", "msg", "action", "move-window-to-workspace", "--window-id", String(w.id), "--focus", "false", "2"]);
                            }
                        }
                    } catch (e) {}
                }
                if (line.includes("WorkspacesChanged") || line.includes("WorkspaceActivated") || line.includes("WindowFocusChanged")) {
                    if (line.includes("WorkspacesChanged")) {
                        try {
                            const ev = JSON.parse(line);
                            const foc = ev.WorkspacesChanged?.workspaces?.find(w => w.is_focused);
                            if (foc?.output) {
                                root.niriFocusedOutput = foc.output;
                                return;
                            }
                        } catch (e) {}
                    }
                    if (!niriFocusedProc.running)
                        niriFocusedProc.running = true;
                }
            }
        }
    }

    Variants {
        id: states

        model: Screens.screens

        ScreenState {}
    }

    Variants {
        id: components

        model: Screens.screens

        Components {}
    }

    component Components: QtObject {
        required property ShellScreen modelData

        property var background
        property var rootWindow
        property var interactionWrapper
        property var bar
        property var panels

        function find(name: string, rootItem: Item): var {
            return CUtils.findChild(rootItem ?? rootWindow?.contentItem, name);
        }

        function findAll(name: string, rootItem: Item): var {
            return CUtils.findChildren(rootItem ?? rootWindow?.contentItem, name);
        }

        function findMatching(pattern: string, rootItem: Item): var {
            return CUtils.findChildrenMatching(rootItem ?? rootWindow?.contentItem, pattern);
        }
    }

    component ComponentRef: QtObject {
        required property ShellScreen screen
        required property string slot
        required property var component

        readonly property QtObject target: ShellState.componentsFor(screen)

        onTargetChanged: {
            if (target)
                target[slot] = component;
        }
        Component.onDestruction: {
            if (target && target[slot] === component)
                target[slot] = null;
        }
    }
}
