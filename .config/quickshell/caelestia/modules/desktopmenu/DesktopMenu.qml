pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Caelestia.Config
import qs.components
import qs.components.containers
import qs.components.effects
import qs.services
import qs.modules.nexus

Scope {
    id: root

    property bool isOpen: false
    property real menuX: 100
    property real menuY: 100
    property real anchorX: 200
    property real anchorY: 200
    property int hoveredIdx: -1
    property ShellScreen activeScreen: Screens.screens[0]

    PersistentProperties {
        id: menuProps

        property bool radialMode: false

        reloadableId: "desktopmenu"
    }

    readonly property var actionsList: [
        { icon: "terminal", title: "Terminal", destructive: false, run: scr => Quickshell.execDetached(["foot"]) },
        { icon: "folder_open", title: "File Manager", destructive: false, run: scr => Quickshell.execDetached(["nautilus"]) },
        { icon: "code", title: "Code Editor (Zed)", destructive: false, run: scr => Quickshell.execDetached(["zeditor"]) },
        { icon: "language", title: "Browser", destructive: false, run: scr => Quickshell.execDetached(["chromium"]) },
        { icon: "apps", title: "Applications", destructive: false, run: scr => { const s = ShellState.forScreen(scr); if (s) s.launcher = true; } },
        { icon: "wallpaper", title: "Change Wallpaper", destructive: false, run: scr => {
            const s = ShellState.forScreen(scr);
            if (s) {
                ShellState.launcherInitialSearch = `${GlobalConfig.launcher.actionPrefix}wallpaper `;
                s.launcher = true;
            }
        } },
        { icon: "settings", title: "Settings", destructive: false, run: scr => WindowFactory.create() },
        { icon: "power_settings_new", title: "Power & Session", destructive: true, run: scr => { const s = ShellState.forScreen(scr); if (s) s.session = true; } }
    ]

    function triggerAction(idx: int, scr: ShellScreen): void {
        if (idx < 0 || idx >= actionsList.length)
            return;
        const act = actionsList[idx];
        root.close();
        act.run(scr);
    }

    function openAt(x: real, y: real, screen: ShellScreen): void {
        hoveredIdx = -1;
        activeScreen = screen ?? ShellState.forActive()?.modelData ?? Screens.screens[0];
        const sw = activeScreen ? activeScreen.width : 1920;
        const sh = activeScreen ? activeScreen.height : 1080;

        // List menu bounds
        const menuW = 240;
        const menuH = 440;
        menuX = Math.max(16, Math.min(x, sw - menuW - 16));
        menuY = Math.max(16, Math.min(y, sh - menuH - 16));

        // Radial menu center bounds (radius = 160)
        const r = 166;
        anchorX = Math.max(r, Math.min(x, sw - r));
        anchorY = Math.max(r, Math.min(y, sh - r));

        isOpen = true;
    }

    function close(): void {
        isOpen = false;
        hoveredIdx = -1;
    }

    IpcHandler {
        function open(): void {
            const scr = ShellState.forActive()?.modelData ?? Screens.screens[0];
            const sw = scr ? scr.width : 1920;
            const sh = scr ? scr.height : 1080;
            root.openAt(Math.round(sw / 2), Math.round(sh / 2), scr);
        }

        function close(): void {
            root.close();
        }

        function toggle(): void {
            if (root.isOpen)
                root.close();
            else
                open();
        }

        target: "desktopmenu"
    }

    LazyLoader {
        id: loader

        active: root.isOpen

        StyledWindow {
            id: win

            screen: root.activeScreen
            name: "desktop-context-menu"

            WlrLayershell.exclusionMode: ExclusionMode.Ignore
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

            color: "transparent"
            surfaceFormat.opaque: false

            anchors.top: true
            anchors.bottom: true
            anchors.left: true
            anchors.right: true

            Shortcut {
                sequence: "Escape"
                enabled: root.isOpen
                onActivated: root.close()
            }

            Shortcut {
                sequence: "Down"
                enabled: root.isOpen
                onActivated: root.hoveredIdx = (root.hoveredIdx + 1) % root.actionsList.length
            }

            Shortcut {
                sequence: "Right"
                enabled: root.isOpen && menuProps.radialMode
                onActivated: root.hoveredIdx = (root.hoveredIdx + 1) % root.actionsList.length
            }

            Shortcut {
                sequence: "Up"
                enabled: root.isOpen
                onActivated: root.hoveredIdx = (root.hoveredIdx <= 0 ? root.actionsList.length - 1 : root.hoveredIdx - 1)
            }

            Shortcut {
                sequence: "Left"
                enabled: root.isOpen && menuProps.radialMode
                onActivated: root.hoveredIdx = (root.hoveredIdx <= 0 ? root.actionsList.length - 1 : root.hoveredIdx - 1)
            }

            Shortcut {
                sequence: "Return"
                enabled: root.isOpen && root.hoveredIdx >= 0
                onActivated: root.triggerAction(root.hoveredIdx, win.screen)
            }

            // Click outside dismiss area
            MouseArea {
                anchors.fill: parent
                acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
                onPressed: root.close()
                onWheel: e => e.accepted = true
            }

            // =========================
            // 1. LIST MENU MODE
            // =========================
            Elevation {
                id: menuContainer

                property real animProgress: 0

                function playOpenAnim(): void {
                    animProgress = 0;
                    listOpenAnim.restart();
                }

                visible: !menuProps.radialMode
                x: root.menuX
                y: root.menuY + (1 - animProgress) * 14
                width: 240
                implicitHeight: contentCol.implicitHeight + Tokens.padding.medium * 2
                scale: 0.76 + 0.24 * animProgress
                opacity: Math.min(1, animProgress * 1.4)

                radius: Tokens.rounding.extraLarge
                level: 3
                transformOrigin: Item.TopLeft

                onVisibleChanged: {
                    if (visible)
                        playOpenAnim();
                }
                Component.onCompleted: {
                    if (visible)
                        playOpenAnim();
                }

                NumberAnimation {
                    id: listOpenAnim
                    target: menuContainer
                    property: "animProgress"
                    from: 0
                    to: 1
                    duration: 320
                    easing.type: Easing.OutBack
                    easing.overshoot: 1.7
                }

                MouseArea {
                    anchors.fill: parent
                    acceptedButtons: Qt.LeftButton | Qt.RightButton
                    onWheel: e => e.accepted = true
                }

                StyledRect {
                    anchors.fill: parent
                    radius: menuContainer.radius
                    color: Colours.palette.m3surfaceContainerHigh
                    border.width: 1
                    border.color: Qt.alpha(Colours.palette.m3outlineVariant, 0.45)

                    ColumnLayout {
                        id: contentCol

                        anchors.fill: parent
                        anchors.margins: Tokens.padding.small
                        spacing: 3

                        // Header with switch-to-Radial button
                        Item {
                            Layout.fillWidth: true
                            implicitHeight: 34

                            RowLayout {
                                anchors.fill: parent
                                anchors.leftMargin: Tokens.padding.medium
                                anchors.rightMargin: Tokens.padding.extraSmall
                                spacing: Tokens.padding.small

                                MaterialIcon {
                                    text: "auto_awesome"
                                    color: Colours.palette.m3primary
                                    fontStyle: Tokens.font.icon.small
                                }

                                StyledText {
                                    Layout.fillWidth: true
                                    text: "DESKTOP"
                                    color: Colours.palette.m3primary
                                    font: Tokens.font.label.small
                                }

                                StyledRect {
                                    implicitWidth: switchRow.implicitWidth + Tokens.padding.medium * 2
                                    implicitHeight: 26
                                    radius: Tokens.rounding.full
                                    color: Colours.palette.m3secondaryContainer

                                    StateLayer {
                                        radius: parent.radius
                                        color: Colours.palette.m3onSecondaryContainer
                                        onClicked: {
                                            root.hoveredIdx = -1;
                                            menuProps.radialMode = true;
                                        }
                                    }

                                    RowLayout {
                                        id: switchRow
                                        anchors.centerIn: parent
                                        spacing: 4

                                        MaterialIcon {
                                            text: "donut_large"
                                            fontStyle: Tokens.font.icon.small
                                            color: Colours.palette.m3onSecondaryContainer
                                        }

                                        StyledText {
                                            text: "Radial"
                                            font: Tokens.font.label.small
                                            color: Colours.palette.m3onSecondaryContainer
                                        }
                                    }
                                }
                            }
                        }

                        Rectangle {
                            Layout.fillWidth: true
                            Layout.leftMargin: Tokens.padding.small
                            Layout.rightMargin: Tokens.padding.small
                            height: 1
                            color: Qt.alpha(Colours.palette.m3outlineVariant, 0.35)
                        }

                        Repeater {
                            model: root.actionsList

                            delegate: ColumnLayout {
                                id: itemWrap

                                required property var modelData
                                required property int index

                                Layout.fillWidth: true
                                spacing: 3

                                Rectangle {
                                    visible: itemWrap.index === 5 || itemWrap.index === 7
                                    Layout.fillWidth: true
                                    Layout.leftMargin: Tokens.padding.small
                                    Layout.rightMargin: Tokens.padding.small
                                    height: 1
                                    color: Qt.alpha(Colours.palette.m3outlineVariant, 0.35)
                                }

                                MenuItemButton {
                                    itemIndex: itemWrap.index
                                    icon: itemWrap.modelData.icon
                                    title: itemWrap.modelData.title
                                    isDestructive: itemWrap.modelData.destructive
                                    opacity: menuContainer.animProgress
                                    transform: Translate {
                                        x: (1 - Math.min(1, Math.max(0, (menuContainer.animProgress - itemWrap.index * 0.04) * 1.35))) * -16
                                    }
                                    onTriggered: root.triggerAction(itemWrap.index, win.screen)
                                }
                            }
                        }
                    }
                }
            }

            // =========================
            // 2. RADIAL (PIE) MENU MODE
            // =========================
            Item {
                id: radialRoot

                readonly property real outerR: 152
                readonly property real innerR: 52
                readonly property int count: root.actionsList.length
                readonly property real sliceAngle: (Math.PI * 2) / count
                property real bloom: 0

                function playBloom(): void {
                    bloom = 0;
                    radialBloomAnim.restart();
                }

                visible: menuProps.radialMode
                width: outerR * 2 + 20
                height: outerR * 2 + 20
                x: root.anchorX - width / 2
                y: root.anchorY - height / 2
                scale: 0.28 + 0.72 * bloom
                rotation: (1 - bloom) * -55
                opacity: Math.min(1, bloom * 1.5)

                onVisibleChanged: {
                    if (visible) {
                        ringCanvas.requestPaint();
                        playBloom();
                    }
                }
                Component.onCompleted: {
                    if (visible)
                        playBloom();
                }

                NumberAnimation {
                    id: radialBloomAnim
                    target: radialRoot
                    property: "bloom"
                    from: 0
                    to: 1
                    duration: 380
                    easing.type: Easing.OutBack
                    easing.overshoot: 1.85
                }

                Connections {
                    function onHoveredIdxChanged(): void {
                        ringCanvas.requestPaint();
                    }
                    target: root
                }

                Canvas {
                    id: ringCanvas

                    anchors.fill: parent
                    antialiasing: true

                    onPaint: {
                        const ctx = getContext("2d");
                        ctx.clearRect(0, 0, width, height);

                        const cx = width / 2;
                        const cy = height / 2;
                        const rOut = radialRoot.outerR;
                        const rIn = radialRoot.innerR;
                        const n = radialRoot.count;
                        const step = radialRoot.sliceAngle;
                        const gap = 0.035;

                        for (let i = 0; i < n; i++) {
                            const start = -Math.PI / 2 - step / 2 + i * step + gap / 2;
                            const end = start + step - gap;
                            const hovered = root.hoveredIdx === i;
                            const destructive = root.actionsList[i].destructive;

                            ctx.beginPath();
                            ctx.arc(cx, cy, rOut, start, end, false);
                            ctx.arc(cx, cy, rIn, end, start, true);
                            ctx.closePath();

                            if (hovered) {
                                ctx.fillStyle = destructive
                                    ? Colours.palette.m3errorContainer.toString()
                                    : Colours.palette.m3primary.toString();
                            } else {
                                ctx.fillStyle = Qt.alpha(Colours.palette.m3surfaceContainerHigh, 0.96).toString();
                            }
                            ctx.fill();

                            ctx.lineWidth = 1.2;
                            ctx.strokeStyle = hovered
                                ? Colours.palette.m3primary.toString()
                                : Qt.alpha(Colours.palette.m3outlineVariant, 0.45).toString();
                            ctx.stroke();
                        }
                    }
                }

                // Sector icons around the ring
                Repeater {
                    model: root.actionsList

                    delegate: Item {
                        required property var modelData
                        required property int index

                        readonly property real angle: -Math.PI / 2 + index * radialRoot.sliceAngle
                        readonly property real midR: ((radialRoot.outerR + radialRoot.innerR) / 2) * (0.4 + 0.6 * radialRoot.bloom)
                        readonly property bool hovered: root.hoveredIdx === index

                        x: radialRoot.width / 2 + Math.cos(angle) * midR - width / 2
                        y: radialRoot.height / 2 + Math.sin(angle) * midR - height / 2
                        width: 40
                        height: 40
                        scale: hovered ? 1.28 : 1.0

                        Behavior on scale {
                            NumberAnimation {
                                duration: 180
                                easing.type: Easing.OutBack
                                easing.overshoot: 2.0
                            }
                        }

                        MaterialIcon {
                            anchors.centerIn: parent
                            text: parent.modelData.icon
                            fontStyle: Tokens.font.icon.large
                            color: {
                                if (parent.hovered) {
                                    return parent.modelData.destructive
                                        ? Colours.palette.m3onErrorContainer
                                        : Colours.palette.m3onPrimary;
                                }
                                return parent.modelData.destructive
                                    ? Colours.palette.m3error
                                    : Colours.palette.m3onSurface;
                            }
                        }
                    }
                }

                // Ring hover + click tracker
                MouseArea {
                    anchors.fill: parent
                    hoverEnabled: true
                    acceptedButtons: Qt.LeftButton | Qt.RightButton
                    cursorShape: Qt.PointingHandCursor

                    function updateHover(mx: real, my: real): void {
                        const dx = mx - radialRoot.width / 2;
                        const dy = my - radialRoot.height / 2;
                        const dist = Math.hypot(dx, dy);
                        if (dist < radialRoot.innerR || dist > radialRoot.outerR + 8) {
                            root.hoveredIdx = -1;
                            return;
                        }
                        let a = Math.atan2(dy, dx) + Math.PI / 2 + radialRoot.sliceAngle / 2;
                        while (a < 0) a += Math.PI * 2;
                        while (a >= Math.PI * 2) a -= Math.PI * 2;
                        root.hoveredIdx = Math.floor(a / radialRoot.sliceAngle) % radialRoot.count;
                    }

                    onPositionChanged: m => updateHover(m.x, m.y)
                    onExited: root.hoveredIdx = -1
                    onClicked: m => {
                        if (m.button === Qt.RightButton) {
                            root.close();
                            return;
                        }
                        updateHover(m.x, m.y);
                        if (root.hoveredIdx >= 0)
                            root.triggerAction(root.hoveredIdx, win.screen);
                    }
                    onWheel: e => e.accepted = true
                }

                // Center Hub: shows hovered label + switches back to List Menu on click
                StyledRect {
                    anchors.centerIn: parent
                    width: radialRoot.innerR * 2 - 8
                    height: width
                    radius: Tokens.rounding.full
                    color: Colours.palette.m3surfaceContainer
                    border.width: 1
                    border.color: Qt.alpha(Colours.palette.m3outlineVariant, 0.5)

                    StateLayer {
                        radius: parent.radius
                        color: Colours.palette.m3onSurface
                        onClicked: {
                            root.hoveredIdx = -1;
                            menuProps.radialMode = false;
                        }
                    }

                    ColumnLayout {
                        anchors.centerIn: parent
                        width: parent.width - 14
                        spacing: 2

                        MaterialIcon {
                            Layout.alignment: Qt.AlignHCenter
                            text: root.hoveredIdx >= 0 ? root.actionsList[root.hoveredIdx].icon : "view_list"
                            fontStyle: Tokens.font.icon.medium
                            color: Colours.palette.m3primary
                        }

                        StyledText {
                            Layout.fillWidth: true
                            horizontalAlignment: Text.AlignHCenter
                            text: root.hoveredIdx >= 0 ? root.actionsList[root.hoveredIdx].title : "List Menu"
                            font: Tokens.font.label.small
                            color: Colours.palette.m3onSurface
                            elide: Text.ElideRight
                            maximumLineCount: 2
                            wrapMode: Text.Wrap
                        }
                    }
                }
            }
        }
    }

    component MenuItemButton: StyledRect {
        id: btn

        required property int itemIndex
        property string icon
        property string title
        property bool isDestructive: false

        signal triggered()

        readonly property bool isHovered: root.hoveredIdx === btn.itemIndex

        Layout.fillWidth: true
        implicitHeight: 40
        radius: Tokens.rounding.medium

        color: {
            if (btn.isHovered) {
                if (btn.isDestructive)
                    return Qt.alpha(Colours.palette.m3errorContainer, 0.7);
                return Qt.alpha(Colours.palette.m3secondaryContainer, 0.8);
            }
            return "transparent";
        }

        scale: mouse.pressed ? 0.97 : (btn.isHovered ? 1.02 : 1.0)

        Behavior on scale {
            Anim { duration: 150; easing: Tokens.anim.standard }
        }

        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: Tokens.padding.medium
            anchors.rightMargin: Tokens.padding.medium
            spacing: Tokens.padding.medium

            MaterialIcon {
                text: btn.icon
                fontStyle: Tokens.font.icon.small
                color: {
                    if (btn.isDestructive && btn.isHovered)
                        return Colours.palette.m3onErrorContainer;
                    if (btn.isHovered)
                        return Colours.palette.m3onSecondaryContainer;
                    return Colours.palette.m3onSurfaceVariant;
                }
            }

            StyledText {
                Layout.fillWidth: true
                text: btn.title
                font: Tokens.font.body.medium
                color: {
                    if (btn.isDestructive && btn.isHovered)
                        return Colours.palette.m3onErrorContainer;
                    if (btn.isHovered)
                        return Colours.palette.m3onSecondaryContainer;
                    return Colours.palette.m3onSurface;
                }
            }
        }

        MouseArea {
            id: mouse
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            acceptedButtons: Qt.LeftButton

            onEntered: root.hoveredIdx = btn.itemIndex
            onExited: {
                if (root.hoveredIdx === btn.itemIndex)
                    root.hoveredIdx = -1;
            }
            onClicked: btn.triggered()
        }
    }
}
