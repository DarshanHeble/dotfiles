pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Caelestia
import Caelestia.Config
import Caelestia.I18n
import qs.components
import qs.components.controls
import qs.services
import qs.modules.launcher.services

Item {
    id: root

    required property ScreenState screenState
    required property var panels
    required property real maxHeight

    readonly property int padding: Tokens.padding.large
    readonly property int rounding: Tokens.rounding.extraLarge

    readonly property var currentList: list.currentList
    readonly property var navStack: currentList?.navStack ?? []

    implicitWidth: listWrapper.width + padding * 2
    implicitHeight: search.height + (breadcrumbsRow.visible ? breadcrumbsRow.height + Tokens.spacing.medium : 0) + listWrapper.height + padding * 2

    // Breadcrumb Navigation Bar placed at the TOP of the drawer
    RowLayout {
        id: breadcrumbsRow

        visible: root.navStack.length > 0 && !list.showWallpapers
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.margins: root.padding
        spacing: Tokens.spacing.small

        // Root crumb (Home)
        StyledRect {
            Layout.preferredHeight: 30
            implicitWidth: rootCrumbRow.implicitWidth + Tokens.padding.medium * 2
            radius: Tokens.rounding.full
            color: Colours.palette.m3primaryContainer

            StateLayer {
                radius: parent.radius
                onClicked: {
                    if (root.currentList && root.currentList.resetNav) {
                        root.currentList.resetNav();
                    }
                }
            }

            RowLayout {
                id: rootCrumbRow
                anchors.centerIn: parent
                spacing: 6

                MaterialIcon {
                    text: "home"
                    fontStyle: Tokens.font.icon.small
                    color: Colours.palette.m3onPrimaryContainer
                }

                StyledText {
                    text: "Root"
                    font: Tokens.font.label.medium
                    color: Colours.palette.m3onPrimaryContainer
                }
            }
        }

        // Crumb items
        Repeater {
            model: root.navStack

            delegate: RowLayout {
                spacing: Tokens.spacing.small

                MaterialIcon {
                    text: "chevron_right"
                    fontStyle: Tokens.font.icon.small
                    color: Colours.palette.m3outline
                }

                StyledRect {
                    Layout.preferredHeight: 30
                    implicitWidth: crumbLabel.implicitWidth + Tokens.padding.medium * 2
                    radius: Tokens.rounding.full
                    color: index === root.navStack.length - 1
                        ? Colours.palette.m3secondaryContainer
                        : Colours.palette.m3surfaceContainerHigh

                    StateLayer {
                        radius: parent.radius
                        onClicked: {
                            if (root.currentList && root.currentList.jumpToNav) {
                                root.currentList.jumpToNav(index);
                            }
                        }
                    }

                    StyledText {
                        id: crumbLabel
                        anchors.centerIn: parent
                        text: modelData.name ?? ""
                        font: Tokens.font.label.medium
                        color: index === root.navStack.length - 1 
                            ? Colours.palette.m3onSecondaryContainer 
                            : Colours.palette.m3onSurface
                    }
                }
            }
        }

        Item {
            Layout.fillWidth: true
        }
    }

    Item {
        id: listWrapper

        implicitWidth: list.width
        implicitHeight: list.height + root.padding

        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: breadcrumbsRow.visible ? breadcrumbsRow.bottom : parent.top
        anchors.topMargin: breadcrumbsRow.visible ? Tokens.spacing.medium : root.padding
        anchors.bottom: search.top
        anchors.bottomMargin: root.padding

        ContentList {
            id: list

            content: root
            screenState: root.screenState
            panels: root.panels
            maxHeight: root.maxHeight - search.implicitHeight - (breadcrumbsRow.visible ? 42 : 0) - root.padding * 3
            search: search
            padding: root.padding
            rounding: root.rounding
        }
    }

    SearchBar {
        id: search

        objectName: "customLauncherSearch"

        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.margins: root.padding
        anchors.bottomMargin: root.padding

        topPadding: Math.round((Tokens.padding.medium + Tokens.padding.large) / 2)
        bottomPadding: Math.round((Tokens.padding.medium + Tokens.padding.large) / 2)

        placeholderText: {
            if (root.navStack && root.navStack.length > 0) {
                const trail = root.navStack.map(i => i.name).join(" > ");
                return `${trail} > Search...`;
            }
            return "Search options, settings, apps, tools (e.g. night, perf, code)...";
        }

        function activateCurrent(): void {
            const curList = list.currentList;
            const currentItem = curList?.currentItem;
            if (currentItem && currentItem.activate) {
                currentItem.activate();
            }
        }

        onAccepted: activateCurrent()

        Keys.onUpPressed: list.currentList?.decrementCurrentIndex()
        Keys.onDownPressed: list.currentList?.incrementCurrentIndex()

        // Right arrow drills down into child action
        Keys.onRightPressed: activateCurrent()

        // Left arrow goes back
        Keys.onLeftPressed: {
            if (search.cursorPosition === 0) {
                const curList = list.currentList;
                if (curList && curList.goBack && curList.goBack()) {
                    return;
                }
            }
        }

        // Smart Escape: Back up one level, or close drawer if at root
        Keys.onEscapePressed: {
            const curList = list.currentList;
            if (curList && curList.goBack && curList.goBack()) {
                return;
            }
            root.screenState.customlauncher = false;
        }

        Keys.onPressed: event => {
            if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
                activateCurrent();
                event.accepted = true;
                return;
            }

            if (!GlobalConfig.launcher.vimKeybinds)
                return;

            if (event.modifiers & Qt.ControlModifier) {
                if (event.key === Qt.Key_J || event.key === Qt.Key_N) {
                    list.currentList?.incrementCurrentIndex();
                    event.accepted = true;
                } else if (event.key === Qt.Key_K || event.key === Qt.Key_P) {
                    list.currentList?.decrementCurrentIndex();
                    event.accepted = true;
                }
            } else if (event.key === Qt.Key_Tab) {
                list.currentList?.incrementCurrentIndex();
                event.accepted = true;
            } else if (event.key === Qt.Key_Backtab || (event.key === Qt.Key_Tab && (event.modifiers & Qt.ShiftModifier))) {
                list.currentList?.decrementCurrentIndex();
                event.accepted = true;
            }
        }

        Component.onCompleted: forceActiveFocus()

        Connections {
            function onCustomlauncherChanged(): void {
                if (root.screenState.customlauncher) {
                    search.forceActiveFocus();
                    // Guarantee initial selection starts at top item when opened
                    if (list.currentList) {
                        list.currentList.currentIndex = 0;
                    }
                } else {
                    search.text = "";
                }
            }

            function onSessionChanged(): void {
                if (!root.screenState.session && root.screenState.customlauncher)
                    search.forceActiveFocus();
            }

            target: root.screenState
        }
    }
}
