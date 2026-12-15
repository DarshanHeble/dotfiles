pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Caelestia.Config
import Caelestia.I18n
import qs.components
import qs.components.controls
import qs.services
import qs.modules.nexus

StyledRect {
    id: root

    required property ScreenState screenState

    readonly property real nonAnimHeight: (layout.implicitHeight + Tokens.padding.large * 2) * (ShellState.audioPanelOpen ? 1 : 0)

    implicitHeight: nonAnimHeight
    opacity: ShellState.audioPanelOpen ? 1 : 0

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
                text: Audio.muted ? "volume_off" : "volume_up"
                fontStyle: Tokens.font.icon.small
                color: Colours.palette.m3primary
            }

            StyledText {
                text: Tr.tr("Audio Output")
                font: Tokens.font.label.medium
                color: Colours.palette.m3onSurface
            }

            Item {
                Layout.fillWidth: true
            }

            StyledText {
                text: Math.round(Audio.volume * 100) + "%"
                font: Tokens.font.label.small
                color: Colours.palette.m3primary
            }

            IconButton {
                icon: Audio.muted ? "volume_off" : "volume_up"
                type: IconButton.Text
                isToggle: true
                checked: Audio.muted
                onClicked: {
                    if (Audio.sink?.audio)
                        Audio.sink.audio.muted = !Audio.sink.audio.muted;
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

        StyledSlider {
            Layout.fillWidth: true
            implicitHeight: Tokens.padding.medium * 2
            radius: Tokens.rounding.small
            value: Audio.volume

            onInteraction: v => Audio.setVolume(v)
        }

        ColumnLayout {
            Layout.fillWidth: true
            Layout.topMargin: Tokens.spacing.extraSmall
            spacing: Tokens.spacing.extraSmall

            Repeater {
                model: Audio.sinks

                delegate: StyledRect {
                    id: sinkBtn

                    required property var modelData
                    readonly property bool active: Audio.sink === modelData

                    Layout.fillWidth: true
                    implicitHeight: sinkRow.implicitHeight + Tokens.padding.small * 2
                    radius: Tokens.rounding.full
                    color: active ? Colours.palette.m3primary : Colours.palette.m3secondaryContainer
                    clip: true

                    StateLayer {
                        radius: parent.radius
                        color: sinkBtn.active ? Colours.palette.m3onPrimary : Colours.palette.m3onSecondaryContainer
                        onClicked: Audio.setAudioSink(sinkBtn.modelData)
                    }

                    RowLayout {
                        id: sinkRow

                        anchors.fill: parent
                        anchors.leftMargin: Tokens.padding.medium
                        anchors.rightMargin: Tokens.padding.medium
                        spacing: Tokens.spacing.small

                        MaterialIcon {
                            text: sinkBtn.active ? "radio_button_checked" : "speaker"
                            fill: sinkBtn.active ? 1 : 0
                            fontStyle: Tokens.font.icon.small
                            color: sinkBtn.active ? Colours.palette.m3onPrimary : Colours.palette.m3onSecondaryContainer
                        }

                        StyledText {
                            Layout.fillWidth: true
                            text: sinkBtn.modelData.description || sinkBtn.modelData.nickname || sinkBtn.modelData.name
                            font: Tokens.font.label.medium
                            color: sinkBtn.active ? Colours.palette.m3onPrimary : Colours.palette.m3onSecondaryContainer
                            elide: Text.ElideMiddle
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
