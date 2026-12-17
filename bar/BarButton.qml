import QtQuick
import qs.core

Rectangle {
    id: root
    property string icon: ""
    property string text: ""
    property color textColor: Theme.fg
    property bool active: false
    property bool interactive: true
    property real maxTextWidth: 1000
    signal clicked()

    readonly property color ink: active ? Theme.bg : textColor

    width: row.width + 16
    height: 22
    radius: Theme.radius
    color: active ? Theme.accent
         : interactive && mouse.containsMouse ? Theme.line : "transparent"

    Row {
        id: row
        anchors.centerIn: parent
        height: parent.height
        spacing: 6
        Label {
            visible: root.icon !== ""
            height: parent.height
            text: root.icon
            color: root.ink
            font.family: Theme.iconFont
            font.pixelSize: 13
            elide: Text.ElideNone
        }
        Label {
            visible: root.text !== ""
            width: Math.min(implicitWidth, root.maxTextWidth)
            height: parent.height
            text: root.text
            color: root.ink
        }
    }
    MouseArea {
        id: mouse
        anchors.fill: parent
        enabled: root.interactive
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
