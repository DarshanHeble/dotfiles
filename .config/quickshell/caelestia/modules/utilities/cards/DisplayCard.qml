pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Caelestia.Config
import Caelestia.I18n
import qs.components
import qs.components.controls
import qs.services

StyledRect {
    id: root

    required property ScreenState screenState

    readonly property real nonAnimHeight: (layout.implicitHeight + Tokens.padding.large * 2) * (Display.panelOpen ? 1 : 0)

    implicitHeight: nonAnimHeight
    opacity: Display.panelOpen ? 1 : 0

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
                text: "display_settings"
                fontStyle: Tokens.font.icon.small
                color: Colours.palette.m3primary
            }

            StyledText {
                text: Tr.tr("Display")
                font: Tokens.font.label.medium
                color: Colours.palette.m3onSurface
            }

            Item {
                Layout.fillWidth: true
            }

            StyledText {
                text: Display.hasExternal ? `${Display.internalName} + ${Display.externalName}` : Display.internalName
                font: Tokens.font.label.small
                color: Colours.palette.m3onSurfaceVariant
            }

            IconButton {
                icon: "tune"
                type: IconButton.Text
                isToggle: false
                isRound: true
                onClicked: {
                    root.screenState.utilities = false;
                    Display.openSettings();
                }
            }
        }

        GridLayout {
            Layout.fillWidth: true
            columns: 2
            columnSpacing: Tokens.spacing.small
            rowSpacing: Tokens.spacing.small

            IconTextButton {
                Layout.fillWidth: true
                icon: "desktop_windows"
                text: Tr.tr("Extend")
                isToggle: true
                checked: Display.mode === "extend"
                enabled: !Display.busy
                onClicked: Display.setMode("extend")
            }

            IconTextButton {
                Layout.fillWidth: true
                icon: "screen_share"
                text: Tr.tr("Mirror")
                isToggle: true
                checked: Display.mode === "mirror"
                enabled: Display.hasExternal && !Display.busy
                onClicked: Display.setMode("mirror")
            }

            IconTextButton {
                Layout.fillWidth: true
                icon: "monitor"
                text: Tr.tr("External")
                isToggle: true
                checked: Display.mode === "external"
                enabled: Display.hasExternal && !Display.busy
                onClicked: Display.setMode("external")
            }

            IconTextButton {
                Layout.fillWidth: true
                icon: "laptop_mac"
                text: Tr.tr("Laptop")
                isToggle: true
                checked: Display.mode === "internal"
                enabled: Display.hasExternal && !Display.busy
                onClicked: Display.setMode("internal")
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            Layout.topMargin: Tokens.spacing.small
            spacing: Tokens.spacing.small
            visible: Display.hasExternal && Display.mode === "extend"

            StyledText {
                text: Tr.tr("External position")
                font: Tokens.font.label.small
                color: Colours.palette.m3onSurfaceVariant
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: Tokens.spacing.small

                IconTextButton {
                    Layout.fillWidth: true
                    icon: "arrow_back"
                    text: Tr.tr("Left")
                    isToggle: true
                    checked: Display.arrangement === "left"
                    enabled: !Display.busy
                    onClicked: Display.setArrangement("left")
                }

                IconTextButton {
                    Layout.fillWidth: true
                    icon: "arrow_forward"
                    text: Tr.tr("Right")
                    isToggle: true
                    checked: Display.arrangement === "right"
                    enabled: !Display.busy
                    onClicked: Display.setArrangement("right")
                }

                IconTextButton {
                    Layout.fillWidth: true
                    icon: "arrow_upward"
                    text: Tr.tr("Above")
                    isToggle: true
                    checked: Display.arrangement === "above"
                    enabled: !Display.busy
                    onClicked: Display.setArrangement("above")
                }

                IconTextButton {
                    Layout.fillWidth: true
                    icon: "arrow_downward"
                    text: Tr.tr("Below")
                    isToggle: true
                    checked: Display.arrangement === "below"
                    enabled: !Display.busy
                    onClicked: Display.setArrangement("below")
                }
            }

            StyledText {
                Layout.topMargin: Tokens.spacing.small
                text: Tr.tr("Main display")
                font: Tokens.font.label.small
                color: Colours.palette.m3onSurfaceVariant
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: Tokens.spacing.small

                IconTextButton {
                    Layout.fillWidth: true
                    icon: "laptop_mac"
                    text: Display.internalName
                    isToggle: true
                    checked: Display.main === "internal"
                    enabled: !Display.busy
                    onClicked: Display.setMain("internal")
                }

                IconTextButton {
                    Layout.fillWidth: true
                    icon: "monitor"
                    text: Display.externalName || Tr.tr("External")
                    isToggle: true
                    checked: Display.main === "external"
                    enabled: !Display.busy
                    onClicked: Display.setMain("external")
                }
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            Layout.topMargin: Tokens.spacing.small
            spacing: Tokens.spacing.small
            visible: Display.hasExternal && Display.mode !== "internal"

            StyledText {
                text: Tr.tr("Refresh rate & scale")
                font: Tokens.font.label.small
                color: Colours.palette.m3onSurfaceVariant
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: Tokens.spacing.small

                IconTextButton {
                    Layout.fillWidth: true
                    icon: "speed"
                    text: "60Hz"
                    isToggle: true
                    checked: Math.abs(Display.extRefresh - 60) <= 2
                    enabled: !Display.busy
                    onClicked: Display.setRefreshRate(60)
                }

                IconTextButton {
                    Layout.fillWidth: true
                    icon: "bolt"
                    text: "100Hz"
                    isToggle: true
                    checked: Math.abs(Display.extRefresh - 100) <= 2
                    enabled: !Display.busy
                    onClicked: Display.setRefreshRate(100)
                }

                IconTextButton {
                    Layout.fillWidth: true
                    icon: "zoom_out"
                    text: "1x"
                    isToggle: true
                    checked: Math.abs(Display.scale - 1.0) < 0.05
                    enabled: !Display.busy
                    onClicked: Display.setScale(1)
                }

                IconTextButton {
                    Layout.fillWidth: true
                    icon: "zoom_in"
                    text: "1.25x"
                    isToggle: true
                    checked: Math.abs(Display.scale - 1.25) < 0.05
                    enabled: !Display.busy
                    onClicked: Display.setScale(1.25)
                }
            }
        }

        Repeater {
            model: Brightness.monitors

            delegate: ColumnLayout {
                id: brightItem

                required property var modelData

                Layout.fillWidth: true
                Layout.topMargin: Tokens.spacing.small
                spacing: 2
                visible: modelData.isDdc || modelData.modelData.name === Display.internalName

                RowLayout {
                    Layout.fillWidth: true

                    MaterialIcon {
                        text: brightItem.modelData.isDdc ? "monitor" : "laptop_mac"
                        fontStyle: Tokens.font.icon.small
                        color: Colours.palette.m3primary
                    }

                    StyledText {
                        text: `${brightItem.modelData.modelData.name} ${Tr.tr("Brightness")}`
                        font: Tokens.font.label.small
                        color: Colours.palette.m3onSurface
                    }

                    Item {
                        Layout.fillWidth: true
                    }

                    StyledText {
                        text: Math.round(brightItem.modelData.brightness * 100) + "%"
                        font: Tokens.font.label.small
                        color: Colours.palette.m3primary
                    }
                }

                StyledSlider {
                    Layout.fillWidth: true
                    implicitHeight: Tokens.padding.medium * 2
                    radius: Tokens.rounding.small
                    value: brightItem.modelData.brightness

                    onInteraction: v => brightItem.modelData.setBrightness(v)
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
