import Quickshell
import Quickshell.Services.SystemTray
import Quickshell.Widgets
import QtQuick

Row {
    id: root
    spacing: 8
    visible: repeater.count > 0

    Repeater {
        id: repeater
        model: SystemTray.items
        IconImage {
            id: icon
            required property SystemTrayItem modelData
            source: modelData.icon
            implicitSize: 16
            anchors.verticalCenter: parent?.verticalCenter

            MouseArea {
                anchors.fill: parent
                acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
                onClicked: e => {
                    const item = icon.modelData;
                    if (e.button === Qt.MiddleButton) item.secondaryActivate();
                    else if (item.hasMenu && (e.button === Qt.RightButton || item.onlyMenu)) {
                        const win = icon.QsWindow.window;
                        const pos = win.contentItem.mapFromItem(icon, 0, 0);
                        item.display(win, pos.x, pos.y);
                    } else item.activate();
                }
            }
        }
    }
}
