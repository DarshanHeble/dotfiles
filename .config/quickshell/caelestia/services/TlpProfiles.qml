pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.UPower

Singleton {
    id: root

    property int profile: 1
    property bool initialized: false
    readonly property int degradationReason: 0
    readonly property int autoTargetProfile: {
        if (!UPower.displayDevice.isLaptopBattery || !UPower.onBattery)
            return 2;
        if (UPower.displayDevice.percentage > 0 && UPower.displayDevice.percentage <= 0.20)
            return 0;
        return 1;
    }

    onAutoTargetProfileChanged: {
        if (initialized)
            setProfile(autoTargetProfile);
    }

    Process {
        id: getProc
        command: ["/home/darshan/.local/bin/tlp-control", "get"]
        running: false
        stdout: StdioCollector {
            onStreamFinished: {
                const res = text.trim();
                if (res === "power-saver") {
                    root.profile = 0;
                } else if (res === "performance") {
                    root.profile = 2;
                } else {
                    root.profile = 1;
                }
                if (!root.initialized) {
                    root.initialized = true;
                    if (root.profile !== root.autoTargetProfile)
                        root.setProfile(root.autoTargetProfile);
                }
            }
        }
    }

    Process {
        id: setProc
        running: false
        onExited: {
            root.refresh();
        }
    }

    Timer {
        interval: 3000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: root.refresh()
    }

    function refresh(): void {
        if (!getProc.running) {
            getProc.running = true;
        }
    }

    function setProfile(p: int): void {
        root.profile = p;
        let mode = "balanced";
        if (p === 0) {
            mode = "power-saver";
        } else if (p === 2) {
            mode = "performance";
        }
        setProc.command = ["/home/darshan/.local/bin/tlp-control", "set", mode];
        setProc.running = true;
    }
}
