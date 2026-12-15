pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Caelestia
import Caelestia.Config
import Caelestia.I18n
import qs.components
import qs.components.controls
import qs.services
import qs.modules.launcher.items

Item {
    id: root

    required property ScreenState screenState
    required property var panels
    required property real maxHeight

    readonly property int padding: Tokens.padding.large
    readonly property var filteredClips: {
        const q = search.text.toLowerCase().trim();
        const all = ClipboardService.clips || [];
        if (!q)
            return all;
        return all.filter(item => (item.text || "").toLowerCase().includes(q));
    }
    readonly property var currentClip: (listView.currentIndex >= 0 && listView.currentIndex < filteredClips.length)
        ? filteredClips[listView.currentIndex]
        : null

    implicitWidth: 880
    implicitHeight: 520

    function syncPreview(): void {
        const clip = root.currentClip;
        if (clip && !clip.isImage && clip.id)
            ClipboardService.loadFullText(String(clip.id));
    }

    function moveSelection(delta: int): void {
        if (listView.count === 0)
            return;
        const next = (listView.currentIndex + delta + listView.count) % listView.count;
        listView.currentIndex = next;
        listView.positionViewAtIndex(next, ListView.Contain);
        syncPreview();
    }

    function deleteCurrent(): void {
        const clip = root.currentClip;
        if (clip && clip.id) {
            const idx = listView.currentIndex;
            ClipboardService.remove(String(clip.id));
            Qt.callLater(() => {
                if (listView.count > 0)
                    listView.currentIndex = Math.min(idx, listView.count - 1);
                syncPreview();
            });
        }
    }

    onVisibleChanged: {
        if (visible) {
            ClipboardService.refresh();
            search.text = "";
            listView.currentIndex = 0;
            search.forceActiveFocus();
            syncPreview();
        }
    }

    onCurrentClipChanged: syncPreview()

    RowLayout {
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.bottom: bottomBar.top
        anchors.margins: root.padding
        spacing: Tokens.spacing.medium

        // Left: searchable clip list
        StyledRect {
            Layout.preferredWidth: 380
            Layout.fillHeight: true
            radius: Tokens.rounding.large
            color: Colours.palette.m3surfaceContainerLow
            clip: true

            ListView {
                id: listView

                anchors.fill: parent
                anchors.margins: Tokens.padding.medium
                spacing: Tokens.spacing.small
                clip: true
                currentIndex: 0
                highlightMoveDuration: 100

                model: ScriptModel {
                    values: root.filteredClips
                }

                onCountChanged: {
                    if (count > 0 && (currentIndex < 0 || currentIndex >= count))
                        currentIndex = 0;
                    root.syncPreview();
                }

                delegate: ClipItem {
                    screenState: root.screenState
                    list: listView
                }

                StyledText {
                    visible: listView.count === 0
                    anchors.centerIn: parent
                    text: Tr.tr("No clipboard history")
                    font: Tokens.font.body.medium
                    color: Colours.palette.m3outline
                }
            }
        }

        // Right: full text / image preview pane
        StyledRect {
            Layout.fillWidth: true
            Layout.fillHeight: true
            radius: Tokens.rounding.large
            color: Colours.palette.m3surfaceContainerLow
            clip: true

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: Tokens.padding.medium
                spacing: Tokens.spacing.small
                visible: root.currentClip !== null

                RowLayout {
                    Layout.fillWidth: true

                    MaterialIcon {
                        text: root.currentClip?.isImage ? "image" : "article"
                        fontStyle: Tokens.font.icon.small
                        color: Colours.palette.m3primary
                    }

                    StyledText {
                        text: root.currentClip?.isImage
                            ? Tr.tr("Image (%1)").arg(root.currentClip?.dims || "Preview")
                            : Tr.tr("Text Preview")
                        font: Tokens.font.label.medium
                        color: Colours.palette.m3onSurface
                    }

                    Item {
                        Layout.fillWidth: true
                    }

                    StyledText {
                        readonly property string fullTxt: ClipboardService.previewId === String(root.currentClip?.id ?? "")
                            ? ClipboardService.fullTextPreview
                            : (root.currentClip?.text ?? "")
                        visible: !root.currentClip?.isImage
                        text: `${fullTxt.length} chars`
                        font: Tokens.font.label.small
                        color: Colours.palette.m3onSurfaceVariant
                    }
                }

                // Image preview
                Item {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    visible: Boolean(root.currentClip?.isImage)

                    Image {
                        anchors.fill: parent
                        source: root.currentClip?.imagePath ?? ""
                        fillMode: Image.PreserveAspectFit
                        asynchronous: true
                        smooth: true
                    }
                }

                // Full scrollable text preview
                Flickable {
                    id: textFlick

                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    visible: !root.currentClip?.isImage
                    contentWidth: width
                    contentHeight: previewText.implicitHeight
                    clip: true

                    TextEdit {
                        id: previewText

                        width: textFlick.width
                        readOnly: true
                        selectByMouse: true
                        wrapMode: Text.Wrap
                        color: Colours.palette.m3onSurface
                        selectionColor: Colours.palette.m3primaryContainer
                        selectedTextColor: Colours.palette.m3onPrimaryContainer
                        font: Tokens.font.body.medium
                        text: {
                            const clip = root.currentClip;
                            if (!clip || clip.isImage)
                                return "";
                            return ClipboardService.previewId === String(clip.id)
                                ? ClipboardService.fullTextPreview
                                : (clip.text ?? "");
                        }
                    }
                }
            }

            StyledText {
                visible: root.currentClip === null
                anchors.centerIn: parent
                text: Tr.tr("Select an item to preview")
                font: Tokens.font.body.medium
                color: Colours.palette.m3outline
            }
        }
    }

    RowLayout {
        id: bottomBar

        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.margins: root.padding
        anchors.bottomMargin: CUtils.clamp(root.padding - Config.border.thickness, 0, root.padding)
        spacing: Tokens.spacing.small

        SearchBar {
            id: search

            Layout.fillWidth: true
            topPadding: Math.round((Tokens.padding.medium + Tokens.padding.large) / 2)
            bottomPadding: Math.round((Tokens.padding.medium + Tokens.padding.large) / 2)
            placeholderText: Tr.tr("Search…  (↑↓/Ctrl+JK navigate · ↵ copy · Del remove)")
            bg.color: Colours.palette.m3surfaceContainerLow

            onTextChanged: listView.currentIndex = 0

            onAccepted: {
                if (listView.count > 0 && listView.currentItem)
                    listView.currentItem.activate();
            }

            Keys.onEscapePressed: root.screenState.clipboard = false
            Keys.onUpPressed: root.moveSelection(-1)
            Keys.onDownPressed: root.moveSelection(1)
            Keys.onDeletePressed: root.deleteCurrent()
            Keys.onPressed: event => {
                if ((event.modifiers & Qt.ControlModifier) && (event.key === Qt.Key_J || event.key === Qt.Key_N)) {
                    root.moveSelection(1);
                    event.accepted = true;
                } else if ((event.modifiers & Qt.ControlModifier) && (event.key === Qt.Key_K || event.key === Qt.Key_P)) {
                    root.moveSelection(-1);
                    event.accepted = true;
                } else if ((event.modifiers & Qt.ControlModifier) && event.key === Qt.Key_D) {
                    root.deleteCurrent();
                    event.accepted = true;
                }
            }
        }

        IconButton {
            icon: "delete_sweep"
            isToggle: false
            isRound: true
            inactiveColour: Colours.palette.m3errorContainer
            inactiveOnColour: Colours.palette.m3onErrorContainer
            onClicked: ClipboardService.clearAll()
        }
    }
}
