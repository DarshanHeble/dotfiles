pragma ComponentBehavior: Bound

import "cards"
import QtQuick
import QtQuick.Layouts
import Caelestia.Config
import qs.components
import qs.services
import qs.modules.bar.popouts as BarPopouts

Item {
    id: root

    required property var props
    required property ScreenState screenState
    required property BarPopouts.Wrapper popouts
    required property matrix4x4 deformMatrix

    readonly property int enabledCards: (idleInhibit.active ? 1 : 0) + (record.active ? 1 : 0) + (NightLight.active ? 1 : 0) + (Display.panelOpen ? 1 : 0) + (ShellState.audioPanelOpen ? 1 : 0) + (ShellState.btPanelOpen ? 1 : 0) + (FocusTimer.panelOpen ? 1 : 0) + (toggles.active ? 1 : 0)
    readonly property real nonAnimHeight: ((idleInhibit.item as IdleInhibit)?.nonAnimHeight ?? 0) + ((record.item as Record)?.nonAnimHeight ?? 0) + (nightlight.item?.nonAnimHeight ?? 0) + (displayCard.item?.nonAnimHeight ?? 0) + (audioCard.item?.nonAnimHeight ?? 0) + (btCard.item?.nonAnimHeight ?? 0) + (focusCard.item?.nonAnimHeight ?? 0) + ((toggles.item as Toggles)?.implicitHeight ?? 0) + layout.spacing * Math.max(0, enabledCards - 1)

    implicitWidth: layout.implicitWidth
    implicitHeight: layout.implicitHeight

    ColumnLayout {
        id: layout

        anchors.fill: parent
        spacing: Tokens.spacing.medium

        Loader {
            id: idleInhibit

            Layout.fillWidth: true
            active: Config.utilities.cards.keepAwake
            visible: active

            sourceComponent: IdleInhibit {
                objectName: "utilitiesKeepAwake"
            }
        }

        Loader {
            id: record

            Layout.fillWidth: true
            active: Config.utilities.cards.recorder
            visible: active
            z: 1

            sourceComponent: Record {
                objectName: "utilitiesScreenRecorder"

                props: root.props
                screenState: root.screenState
            }
        }

        Loader {
            id: nightlight

            Layout.fillWidth: true
            active: true
            visible: active

            sourceComponent: NightLightCard {
                objectName: "utilitiesNightLight"
            }
        }

        Loader {
            id: displayCard

            Layout.fillWidth: true
            active: true
            visible: (item?.implicitHeight ?? 0) > 0

            sourceComponent: DisplayCard {
                objectName: "utilitiesDisplay"

                screenState: root.screenState
            }
        }

        Loader {
            id: audioCard

            Layout.fillWidth: true
            active: true
            visible: (item?.implicitHeight ?? 0) > 0

            sourceComponent: AudioCard {
                objectName: "utilitiesAudio"

                screenState: root.screenState
            }
        }

        Loader {
            id: btCard

            Layout.fillWidth: true
            active: true
            visible: (item?.implicitHeight ?? 0) > 0

            sourceComponent: BluetoothCard {
                objectName: "utilitiesBluetooth"

                screenState: root.screenState
            }
        }

        Loader {
            id: focusCard

            Layout.fillWidth: true
            active: true
            visible: (item?.implicitHeight ?? 0) > 0

            sourceComponent: FocusCard {
                objectName: "utilitiesFocusTimer"
            }
        }

        Loader {
            id: toggles

            Layout.fillWidth: true
            active: Config.utilities.cards.quickToggles
            visible: active

            sourceComponent: Toggles {
                objectName: "utilitiesQuickToggles"

                screenState: root.screenState
                popouts: root.popouts
            }
        }
    }

    RecordingDeleteModal {
        props: root.props
        deformMatrix: root.deformMatrix
    }
}
