pragma ComponentBehavior: Bound

import QtQuick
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

    implicitWidth: listWrapper.width + padding * 2
    implicitHeight: search.height + listWrapper.height + padding + search.anchors.bottomMargin

    Item {
        id: listWrapper

        implicitWidth: list.width
        implicitHeight: list.height + root.padding

        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: search.top
        anchors.bottomMargin: root.padding

        ContentList {
            id: list

            content: root
            screenState: root.screenState
            panels: root.panels
            maxHeight: root.maxHeight - search.implicitHeight - root.padding * 3
            search: search
            padding: root.padding
            rounding: root.rounding
        }
    }

    SearchBar {
        id: search

        objectName: "launcherSearch"

        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.margins: root.padding
        anchors.bottomMargin: CUtils.clamp(root.padding - Config.border.thickness, 0, root.padding)

        topPadding: Math.round((Tokens.padding.medium + Tokens.padding.large) / 2)
        bottomPadding: Math.round((Tokens.padding.medium + Tokens.padding.large) / 2)

        placeholderText: Tr.tr("Type \"%1\" for commands").arg(GlobalConfig.launcher.actionPrefix)

        onAccepted: {
            const currentItem = list.currentList?.currentItem;
            if (currentItem) {
                if (list.showWallpapers) {
                    if (Colours.scheme === "dynamic" && currentItem.modelData.path !== Wallpapers.actualCurrent)
                        Wallpapers.previewColourLock = true;
                    Wallpapers.setWallpaper(currentItem.modelData.path);
                    root.screenState.launcher = false;
                } else if (text.startsWith(GlobalConfig.launcher.actionPrefix)) {
                    if (text.startsWith(`${GlobalConfig.launcher.actionPrefix}calc `))
                        currentItem.onClicked();
                    else if (text.startsWith(`${GlobalConfig.launcher.actionPrefix}clip`) || text === `${GlobalConfig.launcher.actionPrefix}clip`)
                        currentItem.activate();
                    else if (text.startsWith(`${GlobalConfig.launcher.actionPrefix}keys`))
                        root.screenState.launcher = false;
                    else if (text.startsWith(`${GlobalConfig.launcher.actionPrefix}cursor`)) {
                        if (currentItem?.modelData)
                            Cursors.setTheme(currentItem.modelData);
                        root.screenState.launcher = false;
                    }
                    else
                        currentItem.modelData.onClicked(list.currentList);
                } else {
                    Apps.launch(currentItem.modelData);
                    root.screenState.launcher = false;
                }
            }
        }

        Keys.onUpPressed: list.currentList?.decrementCurrentIndex()
        Keys.onDownPressed: list.currentList?.incrementCurrentIndex()
        Keys.onLeftPressed: event => {
            if (text.startsWith(`${GlobalConfig.launcher.actionPrefix}wallpaper`)) {
                list.currentList?.decrementCurrentIndex();
                event.accepted = true;
            }
        }
        Keys.onRightPressed: event => {
            if (text.startsWith(`${GlobalConfig.launcher.actionPrefix}wallpaper`)) {
                list.currentList?.incrementCurrentIndex();
                event.accepted = true;
            }
        }

        Keys.onEscapePressed: root.screenState.launcher = false

        Keys.onPressed: event => {
            if (event.modifiers & Qt.ControlModifier) {
                if (event.key === Qt.Key_J || event.key === Qt.Key_N || event.key === Qt.Key_L) {
                    list.currentList?.incrementCurrentIndex();
                    event.accepted = true;
                } else if (event.key === Qt.Key_K || event.key === Qt.Key_P || event.key === Qt.Key_H) {
                    list.currentList?.decrementCurrentIndex();
                    event.accepted = true;
                } else if (event.key === Qt.Key_U) {
                    text = "";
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

        Component.onCompleted: {
            if (ShellState.launcherInitialSearch.length > 0) {
                search.text = ShellState.launcherInitialSearch;
                ShellState.launcherInitialSearch = "";
            }
            forceActiveFocus();
        }

        Connections {
            function onLauncherChanged(): void {
                if (root.screenState.launcher) {
                    Cursors.refresh();
                    if (ShellState.launcherInitialSearch.length > 0) {
                        search.text = ShellState.launcherInitialSearch;
                        ShellState.launcherInitialSearch = "";
                    }
                    search.forceActiveFocus();
                } else {
                    search.text = "";
                }
            }

            function onSessionChanged(): void {
                if (!root.screenState.session && root.screenState.launcher)
                    search.forceActiveFocus();
            }

            target: root.screenState
        }
    }
}
