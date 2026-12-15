pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Caelestia
import Caelestia.Config
import qs.components
import qs.components.controls
import qs.services
import qs.utils

Item {
    id: root

    required property Brightness.Monitor monitor
    required property ScreenState screenState

    required property real volume
    required property bool muted
    required property real sourceVolume
    required property bool sourceMuted
    required property real brightness
    required property bool detailedMode

    signal toggleDetailed()

    implicitWidth: layout.implicitWidth + Tokens.padding.large + layout.anchors.horizontalCenterOffset * 2
    implicitHeight: layout.implicitHeight + Tokens.padding.large * 2

    ColumnLayout {
        id: layout

        anchors.centerIn: parent
        anchors.horizontalCenterOffset: CUtils.clamp(Tokens.padding.large - Config.border.thickness, 0, Tokens.padding.large) / 2
        spacing: Tokens.spacing.medium

        // Speaker volume
        CustomMouseArea {
            function onWheel(event: WheelEvent) {
                if (event.angleDelta.y > 0)
                    Audio.incrementVolume();
                else if (event.angleDelta.y < 0)
                    Audio.decrementVolume();
            }

            implicitWidth: Tokens.sizes.osd.sliderWidth
            implicitHeight: Tokens.sizes.osd.sliderHeight

            FilledSlider {
                anchors.fill: parent

                icon: Icons.getVolumeIcon(value, root.muted)
                value: root.volume
                to: GlobalConfig.services.maxVolume
                onMoved: Audio.setVolume(value)
            }
        }

        // Microphone volume
        WrappedLoader {
            shouldBeActive: Config.osd.enableMicrophone && (!Config.osd.enableBrightness || !root.screenState.session)

            sourceComponent: CustomMouseArea {
                function onWheel(event: WheelEvent) {
                    if (event.angleDelta.y > 0)
                        Audio.incrementSourceVolume();
                    else if (event.angleDelta.y < 0)
                        Audio.decrementSourceVolume();
                }

                implicitWidth: Tokens.sizes.osd.sliderWidth
                implicitHeight: Tokens.sizes.osd.sliderHeight

                FilledSlider {
                    anchors.fill: parent

                    icon: Icons.getMicVolumeIcon(value, root.sourceMuted)
                    value: root.sourceVolume
                    to: GlobalConfig.services.maxVolume
                    onMoved: Audio.setSourceVolume(value)
                }
            }
        }

        // Brightness
        WrappedLoader {
            shouldBeActive: Config.osd.enableBrightness

            sourceComponent: CustomMouseArea {
                function onWheel(event: WheelEvent) {
                    const monitor = root.monitor;
                    if (!monitor)
                        return;
                    if (event.angleDelta.y > 0)
                        monitor.setBrightness(monitor.brightness + GlobalConfig.services.brightnessIncrement);
                    else if (event.angleDelta.y < 0)
                        monitor.setBrightness(monitor.brightness - GlobalConfig.services.brightnessIncrement);
                }

                implicitWidth: Tokens.sizes.osd.sliderWidth
                implicitHeight: Tokens.sizes.osd.sliderHeight

                FilledSlider {
                    anchors.fill: parent

                    icon: `brightness_${(Math.round(value * 6) + 1)}`
                    value: root.brightness
                    onMoved: root.monitor?.setBrightness(value)
                }
            }
        }

        // Mode toggle button (Compact <-> Detailed)
        CustomMouseArea {
            id: toggleBtn

            implicitWidth: Tokens.sizes.osd.sliderWidth
            implicitHeight: Math.round(Tokens.sizes.osd.sliderWidth * 0.65)

            onClicked: {
                root.toggleDetailed();
            }

            StyledRect {
                anchors.fill: parent
                radius: Tokens.rounding.full
                color: toggleBtn.containsMouse
                    ? Colours.layer(Colours.palette.m3surfaceContainerHigh, 2)
                    : (root.detailedMode
                        ? Colours.palette.m3secondaryContainer
                        : Colours.layer(Colours.palette.m3surfaceContainer, 2))

                Behavior on color {
                    ColorAnimation {
                        duration: Tokens.anim.durations.small
                    }
                }

                MaterialIcon {
                    anchors.centerIn: parent
                    text: root.detailedMode ? "expand_less" : "tune"
                    fontStyle: Tokens.font.icon.small
                    color: root.detailedMode
                        ? Colours.palette.m3onSecondaryContainer
                        : (toggleBtn.containsMouse
                            ? Colours.palette.m3primary
                            : Colours.palette.m3onSurfaceVariant)

                    Behavior on color {
                        ColorAnimation {
                            duration: Tokens.anim.durations.small
                        }
                    }
                }
            }
        }

        // Night Light Warmth
        WrappedLoader {
            shouldBeActive: root.detailedMode

            sourceComponent: CustomMouseArea {
                function onWheel(event: WheelEvent) {
                    const currentWarmth = NightLight.active ? Math.max(0, Math.min(1, (6500 - NightLight.temperature) / 4500)) : 0;
                    const delta = event.angleDelta.y > 0 ? 0.05 : -0.05;
                    const newWarmth = Math.max(0, Math.min(1, currentWarmth + delta));
                    if (newWarmth <= 0.02) {
                        if (NightLight.active)
                            NightLight.toggle();
                    } else {
                        const targetK = Math.round(6500 - newWarmth * 4500);
                        NightLight.setTemperature(targetK);
                    }
                }

                implicitWidth: Tokens.sizes.osd.sliderWidth
                implicitHeight: Tokens.sizes.osd.sliderHeight

                FilledSlider {
                    id: nightLightSlider
                    anchors.fill: parent

                    icon: NightLight.active ? "nights_stay" : "bedtime"
                    value: NightLight.active ? Math.max(0, Math.min(1, (6500 - NightLight.temperature) / 4500)) : 0
                    to: 1.0
                    from: 0.0
                    onMoved: {
                        if (value <= 0.02) {
                            if (NightLight.active)
                                NightLight.toggle();
                        } else {
                            const targetK = Math.round(6500 - value * 4500);
                            NightLight.setTemperature(targetK);
                        }
                    }

                    Binding {
                        target: nightLightSlider
                        property: "value"
                        value: NightLight.active ? Math.max(0, Math.min(1, (6500 - NightLight.temperature) / 4500)) : 0
                        when: !nightLightSlider.pressed
                    }
                }
            }
        }

        // Window Transparency / Opacity
        WrappedLoader {
            shouldBeActive: root.detailedMode

            sourceComponent: CustomMouseArea {
                function onWheel(event: WheelEvent) {
                    if (event.angleDelta.y > 0)
                        WindowOpacity.increment();
                    else if (event.angleDelta.y < 0)
                        WindowOpacity.decrement();
                }

                implicitWidth: Tokens.sizes.osd.sliderWidth
                implicitHeight: Tokens.sizes.osd.sliderHeight

                FilledSlider {
                    id: opacitySlider
                    anchors.fill: parent

                    icon: "opacity"
                    value: WindowOpacity.opacity
                    from: 0.2
                    to: 1.0
                    onMoved: WindowOpacity.setOpacity(value)

                    Binding {
                        target: opacitySlider
                        property: "value"
                        value: WindowOpacity.opacity
                        when: !opacitySlider.pressed
                    }
                }
            }
        }
    }

    component WrappedLoader: Loader {
        required property bool shouldBeActive

        asynchronous: true
        Layout.preferredHeight: shouldBeActive ? Tokens.sizes.osd.sliderHeight : 0
        opacity: shouldBeActive ? 1 : 0
        active: opacity > 0
        visible: active

        Behavior on Layout.preferredHeight {
            Anim {
                type: Anim.Emphasized
            }
        }

        Behavior on opacity {
            Anim {
                type: Anim.DefaultEffects
            }
        }
    }
}
