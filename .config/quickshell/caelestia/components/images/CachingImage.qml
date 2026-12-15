import QtQuick
import Quickshell

Image {
    id: root

    property string path

    asynchronous: true
    fillMode: Image.PreserveAspectCrop
    source: path ? (path.startsWith("file://") || path.startsWith("qrc:") || path.startsWith("http") ? path : "file://" + path) : ""
    sourceSize: {
        const dpr = (QsWindow.window as QsWindow)?.devicePixelRatio ?? 1;
        return Qt.size(width * dpr, height * dpr);
    }
}
