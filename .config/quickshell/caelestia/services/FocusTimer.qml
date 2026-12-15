pragma Singleton

import QtQuick
import Quickshell
import Caelestia.I18n
import qs.components.misc
import qs.services

Singleton {
    id: root

    property bool panelOpen: false
    property bool running: false
    property bool isBreak: false
    property int focusMinutes: 25
    property int breakMinutes: 5
    property int remainingSeconds: focusMinutes * 60
    property bool autoDnd: true
    property bool dndBeforeFocus: false

    readonly property int totalSeconds: (isBreak ? breakMinutes : focusMinutes) * 60
    readonly property real progress: totalSeconds > 0 ? Math.max(0, Math.min(1, 1 - (remainingSeconds / totalSeconds))) : 0
    readonly property string formattedTime: {
        const mins = Math.floor(remainingSeconds / 60);
        const secs = remainingSeconds % 60;
        return `${String(mins).padStart(2, "0")}:${String(secs).padStart(2, "0")}`;
    }

    function toggle(): void {
        if (running)
            pause();
        else
            start();
    }

    function start(): void {
        if (running)
            return;
        if (!isBreak && autoDnd) {
            dndBeforeFocus = Notifs.dnd;
            Notifs.dnd = true;
        }
        running = true;
    }

    function pause(): void {
        running = false;
    }

    function reset(): void {
        running = false;
        if (!isBreak && autoDnd)
            Notifs.dnd = dndBeforeFocus;
        isBreak = false;
        remainingSeconds = focusMinutes * 60;
    }

    function setPreset(focusMins: int, breakMins: int): void {
        running = false;
        if (!isBreak && autoDnd)
            Notifs.dnd = dndBeforeFocus;
        isBreak = false;
        focusMinutes = focusMins;
        breakMinutes = breakMins;
        remainingSeconds = focusMins * 60;
    }

    function skipPhase(): void {
        if (!isBreak) {
            if (autoDnd)
                Notifs.dnd = dndBeforeFocus;
            isBreak = true;
            remainingSeconds = breakMinutes * 60;
        } else {
            isBreak = false;
            remainingSeconds = focusMinutes * 60;
            running = false;
        }
    }

    Timer {
        interval: 1000
        repeat: true
        running: root.running

        onTriggered: {
            if (root.remainingSeconds > 1) {
                root.remainingSeconds--;
            } else if (!root.isBreak) {
                if (root.autoDnd)
                    Notifs.dnd = root.dndBeforeFocus;
                root.isBreak = true;
                root.remainingSeconds = root.breakMinutes * 60;
                Toaster.toast(Tr.tr("Focus complete!"), Tr.tr("Take a %1-minute break").arg(root.breakMinutes), "self_improvement");
            } else {
                root.running = false;
                root.isBreak = false;
                root.remainingSeconds = root.focusMinutes * 60;
                Toaster.toast(Tr.tr("Break over"), Tr.tr("Ready for another %1m focus session").arg(root.focusMinutes), "timer");
            }
        }
    }
}
