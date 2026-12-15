pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell.Services.UPower
import Caelestia.Config
import Caelestia.I18n
import qs.components
import qs.services

Item {
    id: root

    readonly property date today: Time.date

    anchors.fill: parent
    anchors.margins: Tokens.padding.large

    ColumnLayout {
        anchors.fill: parent
        spacing: Tokens.spacing.medium

        RowLayout {
            Layout.fillWidth: true

            MaterialIcon {
                text: "calendar_month"
                fontStyle: Tokens.font.icon.medium
                color: Colours.palette.m3primary
            }

            StyledText {
                text: Time.format("MMMM yyyy")
                font: Tokens.font.title.medium
                color: Colours.palette.m3onSurface
            }

            Item {
                Layout.fillWidth: true
            }

            StyledText {
                text: Time.format("dddd")
                font: Tokens.font.label.medium
                color: Colours.palette.m3primary
            }
        }

        DayOfWeekRow {
            Layout.fillWidth: true
            locale: Qt.locale()

            delegate: StyledText {
                required property var model

                text: model.shortName.slice(0, 2)
                horizontalAlignment: Text.AlignHCenter
                font: Tokens.font.label.small
                color: Colours.palette.m3onSurfaceVariant
            }
        }

        MonthGrid {
            Layout.fillWidth: true
            Layout.fillHeight: true
            month: root.today.getMonth()
            year: root.today.getFullYear()
            locale: Qt.locale()

            delegate: Item {
                required property var model

                readonly property bool isToday: model.year === root.today.getFullYear()
                    && model.month === root.today.getMonth()
                    && model.day === root.today.getDate()

                StyledRect {
                    anchors.centerIn: parent
                    width: Math.min(parent.width, parent.height, 34)
                    height: width
                    radius: Tokens.rounding.full
                    color: parent.isToday ? Colours.palette.m3primary : "transparent"

                    StyledText {
                        anchors.centerIn: parent
                        text: parent.parent.model.day
                        font: Tokens.font.label.medium
                        color: parent.parent.isToday
                            ? Colours.palette.m3onPrimary
                            : (parent.parent.model.month === root.today.getMonth()
                                ? Colours.palette.m3onSurface
                                : Qt.alpha(Colours.palette.m3onSurfaceVariant, 0.45))
                    }
                }
            }
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: Tokens.spacing.medium

            RowLayout {
                spacing: Tokens.spacing.extraSmall

                MaterialIcon {
                    text: Nmcli.isConnected ? "wifi" : "wifi_off"
                    fontStyle: Tokens.font.icon.small
                    color: Nmcli.isConnected ? Colours.palette.m3primary : Colours.palette.m3onSurfaceVariant
                }

                StyledText {
                    text: Nmcli.isConnected && Nmcli.activeConnection ? Nmcli.activeConnection : Tr.tr("Offline")
                    font: Tokens.font.label.small
                    color: Colours.palette.m3onSurfaceVariant
                    elide: Text.ElideRight
                }
            }

            Item {
                Layout.fillWidth: true
            }

            RowLayout {
                visible: UPower.displayDevice.isLaptopBattery
                spacing: Tokens.spacing.extraSmall

                MaterialIcon {
                    text: UPower.onBattery ? "battery_std" : "battery_charging_full"
                    fontStyle: Tokens.font.icon.small
                    color: Colours.palette.m3primary
                }

                StyledText {
                    text: Math.round(UPower.displayDevice.percentage * 100) + "%"
                    font: Tokens.font.label.small
                    color: Colours.palette.m3onSurfaceVariant
                }
            }
        }
    }
}
