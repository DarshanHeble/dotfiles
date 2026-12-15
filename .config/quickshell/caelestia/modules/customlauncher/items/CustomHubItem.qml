pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Caelestia.Config
import qs.components
import qs.services

Item {
    id: root

    required property var modelData
    required property ScreenState screenState
    required property int index
    property var list

    implicitHeight: Tokens.sizes.launcher.itemHeight

    anchors.left: parent?.left
    anchors.right: parent?.right

    readonly property bool isSelected: root.list?.currentIndex === root.index
    readonly property bool hasChildren: Boolean(root.modelData && (root.modelData.hasSubactions === true || root.modelData.children !== undefined))
    readonly property bool isToggle: Boolean(root.modelData && root.modelData.isToggle)
    readonly property bool isActive: Boolean(root.modelData && (typeof root.modelData.active === "function" ? root.modelData.active() : root.modelData.active))
    readonly property string badgeText: {
        if (!root.modelData) return "";
        if (typeof root.modelData.badge === "function") return root.modelData.badge();
        if (root.modelData.badge) return root.modelData.badge;
        if (root.isToggle) return root.isActive ? "ON" : "OFF";
        return "";
    }

    function activate(): void {
        if (root.list) {
            root.list.currentIndex = root.index;
        }

        if (root.hasChildren) {
            if (root.list && root.list.drillDown) {
                root.list.drillDown(root.modelData);
            }
        } else if (root.modelData && root.modelData.action) {
            root.modelData.action();
            if (!root.modelData.keepOpen) {
                root.screenState.customlauncher = false;
            }
        }
    }

    StateLayer {
        radius: Tokens.rounding.large
        onClicked: root.activate()
    }

    Item {
        anchors.fill: parent
        anchors.leftMargin: Tokens.padding.medium
        anchors.rightMargin: Tokens.padding.medium
        anchors.margins: Tokens.padding.small

        // Left Icon Container
        StyledRect {
            id: iconWrapper
            anchors.left: parent.left
            anchors.verticalCenter: parent.verticalCenter
            implicitWidth: 36
            implicitHeight: 36
            radius: Tokens.rounding.medium
            color: root.isToggle && root.isActive 
                ? Colours.palette.m3primary 
                : Qt.alpha(Colours.palette.m3primary, 0.14)

            MaterialIcon {
                anchors.centerIn: parent
                text: root.modelData?.icon ?? "star"
                fontStyle: Tokens.font.icon.medium
                color: root.isToggle && root.isActive 
                    ? Colours.palette.m3onPrimary 
                    : Colours.palette.m3primary
            }

            Behavior on color {
                CAnim { duration: 150 }
            }
        }

        // Details matching official Caelestia AppItem exactly
        Item {
            anchors.left: iconWrapper.right
            anchors.leftMargin: Tokens.spacing.medium
            anchors.right: trailingRow.left
            anchors.rightMargin: Tokens.spacing.small
            anchors.verticalCenter: iconWrapper.verticalCenter
            implicitHeight: name.implicitHeight + desc.implicitHeight

            StyledText {
                id: name
                anchors.left: parent.left
                anchors.right: parent.right
                text: root.modelData?.name ?? ""
                font: Tokens.font.body.medium
                elide: Text.ElideRight
            }

            StyledText {
                id: desc
                anchors.top: name.bottom
                anchors.left: parent.left
                anchors.right: parent.right
                text: root.modelData?.desc ?? ""
                font: Tokens.font.body.small
                color: Colours.palette.m3outline
                elide: Text.ElideRight
            }
        }

        // Trailing elements (Badge and Chevron Arrow)
        RowLayout {
            id: trailingRow
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            spacing: Tokens.spacing.small

            // Status Badge / Chip
            StyledRect {
                visible: root.badgeText.length > 0
                Layout.alignment: Qt.AlignVCenter
                implicitWidth: badgeLabel.implicitWidth + Tokens.padding.small * 2
                implicitHeight: badgeLabel.implicitHeight + Tokens.padding.extraSmall
                radius: Tokens.rounding.small
                color: root.isActive 
                    ? Qt.alpha(Colours.palette.m3primary, 0.2) 
                    : Qt.alpha(Colours.palette.m3surfaceContainerHighest, 0.8)

                StyledText {
                    id: badgeLabel
                    anchors.centerIn: parent
                    text: root.badgeText
                    font: Tokens.font.label.small
                    color: root.isActive ? Colours.palette.m3primary : Colours.palette.m3onSurface
                }

                Behavior on color {
                    CAnim { duration: 150 }
                }
            }

            // Right Arrow for items with subactions
            MaterialIcon {
                visible: root.hasChildren
                Layout.alignment: Qt.AlignVCenter
                text: "chevron_right"
                fontStyle: Tokens.font.icon.medium
                color: Colours.palette.m3onSurfaceVariant
            }
        }
    }
}
