pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell.Bluetooth
import Caelestia.Config
import Caelestia.I18n
import qs.components
import qs.components.controls
import qs.services
import qs.modules.nexus

StyledRect {
    id: root

    required property ScreenState screenState

    readonly property bool btEnabled: Bluetooth.defaultAdapter?.enabled ?? false // qmllint disable unresolved-type
    readonly property var pairedDevices: Bluetooth.devices.values.filter(d => d.bonded).sort((a, b) => (b.connected - a.connected) || a.name.localeCompare(b.name)) // qmllint disable unresolved-type
    readonly property real nonAnimHeight: (layout.implicitHeight + Tokens.padding.large * 2) * (ShellState.btPanelOpen ? 1 : 0)

    implicitHeight: nonAnimHeight
    opacity: ShellState.btPanelOpen ? 1 : 0

    radius: Tokens.rounding.large
    color: Colours.tPalette.m3surfaceContainer
    clip: true

    ColumnLayout {
        id: layout

        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.margins: Tokens.padding.large
        spacing: Tokens.spacing.small

        RowLayout {
            Layout.fillWidth: true

            MaterialIcon {
                text: "bluetooth"
                fontStyle: Tokens.font.icon.small
                color: Colours.palette.m3primary
            }

            StyledText {
                text: Tr.tr("Bluetooth")
                font: Tokens.font.label.medium
                color: Colours.palette.m3onSurface
            }

            Item {
                Layout.fillWidth: true
            }

            IconButton {
                icon: root.btEnabled ? "power_settings_new" : "power_off"
                type: IconButton.Text
                isToggle: true
                checked: root.btEnabled
                onClicked: {
                    const adapter = Bluetooth.defaultAdapter; // qmllint disable unresolved-type
                    if (adapter)
                        adapter.enabled = !adapter.enabled;
                }
            }

            IconButton {
                icon: "tune"
                type: IconButton.Text
                isToggle: false
                isRound: true
                onClicked: {
                    root.screenState.utilities = false;
                    WindowFactory.create();
                }
            }
        }

        StyledText {
            visible: !root.btEnabled || root.pairedDevices.length === 0
            text: !root.btEnabled ? Tr.tr("Bluetooth is off") : Tr.tr("No paired devices")
            font: Tokens.font.label.small
            color: Colours.palette.m3onSurfaceVariant
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: Tokens.spacing.extraSmall
            visible: root.btEnabled && root.pairedDevices.length > 0

            Repeater {
                model: root.pairedDevices

                delegate: StyledRect {
                    id: devBtn

                    required property var modelData
                    readonly property bool active: modelData.connected

                    Layout.fillWidth: true
                    implicitHeight: devRow.implicitHeight + Tokens.padding.small * 2
                    radius: Tokens.rounding.full
                    color: active ? Colours.palette.m3primary : Colours.palette.m3secondaryContainer
                    clip: true

                    StateLayer {
                        radius: parent.radius
                        color: devBtn.active ? Colours.palette.m3onPrimary : Colours.palette.m3onSecondaryContainer
                        onClicked: devBtn.modelData.connected = !devBtn.modelData.connected
                    }

                    RowLayout {
                        id: devRow

                        anchors.fill: parent
                        anchors.leftMargin: Tokens.padding.medium
                        anchors.rightMargin: Tokens.padding.medium
                        spacing: Tokens.spacing.small

                        MaterialIcon {
                            text: devBtn.active ? "bluetooth_connected" : "bluetooth"
                            fill: devBtn.active ? 1 : 0
                            fontStyle: Tokens.font.icon.small
                            color: devBtn.active ? Colours.palette.m3onPrimary : Colours.palette.m3onSecondaryContainer
                        }

                        StyledText {
                            Layout.fillWidth: true
                            text: devBtn.modelData.name || devBtn.modelData.address
                            font: Tokens.font.label.medium
                            color: devBtn.active ? Colours.palette.m3onPrimary : Colours.palette.m3onSecondaryContainer
                            elide: Text.ElideRight
                            maximumLineCount: 1
                        }
                    }
                }
            }
        }
    }

    Behavior on implicitHeight {
        Anim {}
    }

    Behavior on opacity {
        Anim {
            type: Anim.SlowEffects
        }
    }
}
