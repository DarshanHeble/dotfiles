pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import Caelestia
import Caelestia.Config
import Caelestia.I18n
import qs.services

Singleton {
    id: root

    property bool active: false
    property int temperature: 3500
    property int _pendingTemp: 3500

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
        command: ["/home/darshan/.local/bin/nightlight-control", "get-status"]
        running: false
        stdout: StdioCollector {
            onStreamFinished: {
                if (!toggleProc.running && !setTempProc.running) {
                    root.active = (text.trim() === "on");
                }
            }
        }
    }

    Process {
        id: tempProc
        command: ["/home/darshan/.local/bin/nightlight-control", "get-temp"]
        running: false
        stdout: StdioCollector {
            onStreamFinished: {
                if (!setTempProc.running) {
                    const val = parseInt(text.trim());
                    if (!isNaN(val) && val >= 1000 && val <= 6500) {
                        root.temperature = val;
                    }
                }
            }
        }
    }

    function checkStatus(): void {
        if (!statusProc.running && !toggleProc.running)
            statusProc.running = true;
        if (!tempProc.running)
            tempProc.running = true;
    }

    function toggle(): void {
        root.active = !root.active;
        toggleProc.command = ["/home/darshan/.local/bin/nightlight-control", root.active ? "on" : "off"];
        toggleProc.running = true;
    }

    Timer {
        id: throttleTimer
        interval: 16
        repeat: false
        onTriggered: {
            if (setTempProc.running) {
                throttleTimer.restart();
                return;
            }
            if (root._pendingTemp !== root.temperature) {
                root.temperature = root._pendingTemp;
                root.active = root.temperature < 6400;
                setTempProc.command = ["/home/darshan/.local/bin/nightlight-control", "set-temp", String(root.temperature)];
                setTempProc.running = true;
            }
        }
    }

    function setTemperature(temp: int): void {
        _pendingTemp = temp;
        root.temperature = temp;
        root.active = temp < 6400;
        if (!throttleTimer.running)
            throttleTimer.restart();
    }

    Process {
        id: toggleProc
        running: false
        onExited: {
            checkStatus();
        }
    }

    Process {
        id: setTempProc
        running: false
        onExited: {
            if (root._pendingTemp !== root.temperature) {
                throttleTimer.restart();
            }
        }
    }
}
