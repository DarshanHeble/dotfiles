pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Caelestia.Config
import qs.components
import qs.components.containers
import qs.components.controls
import qs.services
import qs.modules.launcher.items
import qs.modules.launcher.services

StyledListView {
    id: root

    required property SearchBar search
    required property ScreenState screenState

    property string displayText

    readonly property string requestedState: stateForText(search.text)
    readonly property string displayState: stateForText(displayText)

    onRequestedStateChanged: {
        if (requestedState === "cursor")
            Cursors.refresh();
    }

    function syncDisplayText(): void {
        if (screenState.launcher && requestedState === displayState)
            displayText = search.text;
    }

    function stateForText(text: string): string {
        const prefix = GlobalConfig.launcher.actionPrefix;
        if (text.startsWith(prefix)) {
            for (const action of ["calc", "scheme", "variant", "clip", "keys", "cursor"])
                if (text.startsWith(`${prefix}${action} `) || text === `${prefix}${action}`)
                    return action;

            return "actions";
        }

        return "apps";
    }

    function resultsForText(text: string): var {
        switch (stateForText(text)) {
        case "actions":
            return Actions.query(text);
        case "calc":
            return [0];
        case "clip":
            const prefix = GlobalConfig.launcher.actionPrefix;
            let q = text.startsWith(`${prefix}clip `) ? text.slice(`${prefix}clip `.length).toLowerCase().trim() : "";
            const all = ClipboardService.clips || [];
            if (!q) return all;
            return all.filter(item => item.text.toLowerCase().includes(q));
        case "keys":
            const kPrefix = GlobalConfig.launcher.actionPrefix;
            let kq = text.startsWith(`${kPrefix}keys `) ? text.slice(`${kPrefix}keys `.length).toLowerCase().trim() : "";
            const allKeys = Keybinds.items || [];
            if (!kq) return allKeys;
            return allKeys.filter(item => (item.key || "").toLowerCase().includes(kq) || (item.desc || "").toLowerCase().includes(kq));
        case "cursor":
            const cPrefix = GlobalConfig.launcher.actionPrefix;
            let cq = text.startsWith(`${cPrefix}cursor `) ? text.slice(`${cPrefix}cursor `.length).toLowerCase().trim() : "";
            const allCursors = Cursors.themes || [];
            if (!cq) return allCursors;
            return allCursors.filter(t => t.toLowerCase().includes(cq));
        case "scheme":
            return Schemes.query(text);
        case "variant":
            return M3Variants.query(text);
        default:
            return Apps.search(text);
        }
    }

    model: ScriptModel {
        values: root.resultsForText(root.displayText)
        onValuesChanged: root.currentIndex = 0
    }

    spacing: Tokens.spacing.small
    orientation: Qt.Vertical
    implicitHeight: (Tokens.sizes.launcher.itemHeight + spacing) * Math.min(Config.launcher.maxShown, count) - spacing

    preferredHighlightBegin: 0
    preferredHighlightEnd: height
    highlightRangeMode: ListView.ApplyRange

    highlightFollowsCurrentItem: false
    highlight: StyledRect {
        radius: Tokens.rounding.large
        color: Colours.palette.m3onSurface
        opacity: 0.08

        y: root.currentItem?.y ?? 0
        implicitWidth: root.width
        implicitHeight: root.currentItem?.implicitHeight ?? 0

        Behavior on y {
            Anim {}
        }
    }

    state: screenState.launcher ? requestedState : displayState

    onStateChanged: {
        if (state === "scheme" || state === "variant")
            Schemes.reload();
    }

    Component.onCompleted: displayText = search.text

    states: [
        State {
            name: "apps"

            PropertyChanges {
                root.delegate: appItem
            }
        },
        State {
            name: "actions"

            PropertyChanges {
                root.delegate: actionItem
            }
        },
        State {
            name: "calc"

            PropertyChanges {
                root.delegate: calcItem
            }
        },
        State {
            name: "clip"

            PropertyChanges {
                root.delegate: clipItem
            }
        },
        State {
            name: "keys"

            PropertyChanges {
                root.delegate: keybindItem
            }
        },
        State {
            name: "cursor"

            PropertyChanges {
                root.delegate: cursorItem
            }
        },
        State {
            name: "scheme"

            PropertyChanges {
                root.delegate: schemeItem
            }
        },
        State {
            name: "variant"

            PropertyChanges {
                root.delegate: variantItem
            }
        }
    ]

    transitions: Transition {
        SequentialAnimation {
            ParallelAnimation {
                Anim {
                    target: root
                    property: "opacity"
                    from: 1
                    to: 0
                    duration: Tokens.anim.durations.small
                    easing: Tokens.anim.standardAccel
                }
                Anim {
                    target: root
                    property: "scale"
                    from: 1
                    to: 0.9
                    duration: Tokens.anim.durations.small
                    easing: Tokens.anim.standardAccel
                }
            }
            PropertyAction {
                target: root
                property: "delegate"
                value: null
            }
            ScriptAction {
                script: root.displayText = root.search.text
            }
            PropertyAction {
                target: root
                property: "delegate"
            }
            ParallelAnimation {
                Anim {
                    target: root
                    property: "opacity"
                    from: 0
                    to: 1
                    duration: Tokens.anim.durations.small
                    easing: Tokens.anim.standardDecel
                }
                Anim {
                    target: root
                    property: "scale"
                    from: 0.9
                    to: 1
                    duration: Tokens.anim.durations.small
                    easing: Tokens.anim.standardDecel
                }
            }
            PropertyAction {
                targets: [root.add, root.remove]
                property: "enabled"
                value: true
            }
        }
    }

    StyledScrollBar.vertical: StyledScrollBar {
        flickable: root
    }

    add: Transition {
        enabled: !root.state

        Anim {
            type: Anim.DefaultEffects
            property: "opacity"
            from: 0
            to: 1
        }
    }

    remove: Transition {
        enabled: !root.state

        Anim {
            type: Anim.DefaultEffects
            property: "opacity"
            from: 1
            to: 0
        }
    }

    move: Transition {
        Anim {
            property: "y"
        }
        Anim {
            type: Anim.DefaultEffects
            property: "opacity"
            to: 1
        }
    }

    addDisplaced: Transition {
        Anim {
            property: "y"
            type: Anim.StandardSmall
        }
        Anim {
            type: Anim.DefaultEffects
            property: "opacity"
            to: 1
        }
    }

    displaced: Transition {
        Anim {
            property: "y"
        }
        Anim {
            type: Anim.DefaultEffects
            property: "opacity"
            to: 1
        }
    }

    Component {
        id: appItem

        AppItem {
            screenState: root.screenState
        }
    }

    Component {
        id: actionItem

        ActionItem {
            list: root
        }
    }

    Component {
        id: calcItem

        CalcItem {
            list: root
        }
    }

    Component {
        id: clipItem

        ClipItem {
            screenState: root.screenState
            list: root
        }
    }

    Component {
        id: keybindItem

        Item {
            id: kbRoot

            required property var modelData

            implicitHeight: 46
            anchors.left: parent?.left
            anchors.right: parent?.right

            StateLayer {
                radius: Tokens.rounding.large
                onClicked: root.screenState.launcher = false
            }

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: Tokens.padding.medium
                anchors.rightMargin: Tokens.padding.medium
                spacing: Tokens.spacing.medium

                MaterialIcon {
                    text: "keyboard"
                    fontStyle: Tokens.font.icon.medium
                    color: Colours.palette.m3primary
                }

                StyledText {
                    Layout.fillWidth: true
                    text: kbRoot.modelData?.desc ?? ""
                    font: Tokens.font.body.medium
                    color: Colours.palette.m3onSurface
                    elide: Text.ElideRight
                    maximumLineCount: 1
                }

                StyledRect {
                    implicitWidth: keyLabel.implicitWidth + Tokens.padding.medium * 2
                    implicitHeight: keyLabel.implicitHeight + Tokens.padding.small
                    radius: Tokens.rounding.small
                    color: Colours.palette.m3secondaryContainer

                    StyledText {
                        id: keyLabel

                        anchors.centerIn: parent
                        text: kbRoot.modelData?.key ?? ""
                        font: Tokens.font.label.medium
                        color: Colours.palette.m3onSecondaryContainer
                    }
                }
            }
        }
    }

    Component {
        id: cursorItem

        Item {
            id: curRoot

            required property string modelData
            readonly property bool isActive: modelData === Cursors.current

            implicitHeight: 46
            anchors.left: parent?.left
            anchors.right: parent?.right

            StateLayer {
                radius: Tokens.rounding.large
                onClicked: {
                    Cursors.setTheme(curRoot.modelData);
                    root.screenState.launcher = false;
                }
            }

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: Tokens.padding.medium
                anchors.rightMargin: Tokens.padding.medium
                spacing: Tokens.spacing.medium

                MaterialIcon {
                    text: "arrow_selector_tool"
                    fontStyle: Tokens.font.icon.medium
                    color: curRoot.isActive ? Colours.palette.m3primary : Colours.palette.m3onSurfaceVariant
                }

                StyledText {
                    Layout.fillWidth: true
                    text: curRoot.modelData
                    font: Tokens.font.body.medium
                    color: Colours.palette.m3onSurface
                    elide: Text.ElideRight
                }

                StyledRect {
                    visible: curRoot.isActive
                    implicitWidth: activeLbl.implicitWidth + Tokens.padding.medium * 2
                    implicitHeight: activeLbl.implicitHeight + Tokens.padding.small
                    radius: Tokens.rounding.small
                    color: Colours.palette.m3primaryContainer

                    StyledText {
                        id: activeLbl

                        anchors.centerIn: parent
                        text: "Active"
                        font: Tokens.font.label.small
                        color: Colours.palette.m3onPrimaryContainer
                    }
                }
            }
        }
    }

    Component {
        id: schemeItem

        SchemeItem {
            list: root
        }
    }

    Component {
        id: variantItem

        VariantItem {
            list: root
        }
    }

    Connections {
        function onTextChanged() {
            root.syncDisplayText();
        }

        target: root.search
    }

    Connections {
        function onLauncherChanged() {
            root.syncDisplayText();
        }

        target: root.screenState
    }
}
