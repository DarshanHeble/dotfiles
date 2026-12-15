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

    readonly property real nonAnimHeight: (layout.implicitHeight + Tokens.padding.large * 2) * (FocusTimer.panelOpen ? 1 : 0)

    implicitHeight: nonAnimHeight
    opacity: FocusTimer.panelOpen ? 1 : 0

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
                text: FocusTimer.isBreak ? "self_improvement" : "timer"
                fontStyle: Tokens.font.icon.small
                color: Colours.palette.m3primary
            }

            StyledText {
                text: FocusTimer.isBreak ? Tr.tr("Break") : Tr.tr("Focus Timer")
                font: Tokens.font.label.medium
                color: Colours.palette.m3onSurface
            }

            Item {
                Layout.fillWidth: true
            }

            IconTextButton {
                icon: FocusTimer.autoDnd ? "notifications_off" : "notifications"
                text: Tr.tr("DND")
                isToggle: true
                checked: FocusTimer.autoDnd
                onClicked: FocusTimer.autoDnd = !FocusTimer.autoDnd
            }
        }

        StyledText {
            Layout.alignment: Qt.AlignHCenter
            text: FocusTimer.formattedTime
            font: Tokens.font.display.small
            color: FocusTimer.running ? Colours.palette.m3primary : Colours.palette.m3onSurface
        }

        StyledRect {
            Layout.fillWidth: true
            implicitHeight: 6
            radius: Tokens.rounding.full
            color: Colours.palette.m3surfaceContainerHighest

            StyledRect {
                anchors.left: parent.left
                anchors.top: parent.top
                anchors.bottom: parent.bottom
                width: parent.width * FocusTimer.progress
                radius: Tokens.rounding.full
                color: FocusTimer.isBreak ? Colours.palette.m3tertiary : Colours.palette.m3primary

                Behavior on width {
                    Anim {}
                }
            }
        }

        RowLayout {
            Layout.fillWidth: true
            Layout.topMargin: Tokens.spacing.extraSmall
            spacing: Tokens.spacing.small

            IconTextButton {
                Layout.fillWidth: true
                icon: FocusTimer.running ? "pause" : "play_arrow"
                text: FocusTimer.running ? Tr.tr("Pause") : Tr.tr("Start")
                isToggle: true
                checked: FocusTimer.running
                onClicked: FocusTimer.toggle()
            }

            IconButton {
                icon: "refresh"
                isToggle: false
                isRound: true
                onClicked: FocusTimer.reset()
            }

            IconButton {
                icon: "skip_next"
                isToggle: false
                isRound: true
                onClicked: FocusTimer.skipPhase()
            }
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: Tokens.spacing.small

            IconTextButton {
                Layout.fillWidth: true
                icon: "bolt"
                text: "25 / 5m"
                isToggle: true
                checked: FocusTimer.focusMinutes === 25
                onClicked: FocusTimer.setPreset(25, 5)
            }

            IconTextButton {
                Layout.fillWidth: true
                icon: "hourglass_bottom"
                text: "50 / 10m"
                isToggle: true
                checked: FocusTimer.focusMinutes === 50
                onClicked: FocusTimer.setPreset(50, 10)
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
