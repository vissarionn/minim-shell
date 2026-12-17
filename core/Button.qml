import QtQuick

Rectangle {
    id: root
    property alias text: label.text
    property alias align: label.horizontalAlignment
    property bool active: false
    property color textColor: Theme.fg
    property alias fontFamily: label.font.family
    signal clicked()

    implicitWidth: label.implicitWidth + 16
    implicitHeight: 22
    radius: Theme.radius
    color: active ? Theme.accent : mouse.containsMouse ? Theme.line : "transparent"

    Label {
        id: label
        anchors.fill: parent
        anchors.leftMargin: 8
        anchors.rightMargin: 8
        horizontalAlignment: Text.AlignHCenter
        color: root.active ? Theme.bg : root.textColor
    }
    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
