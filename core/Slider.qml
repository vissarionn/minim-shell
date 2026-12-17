import QtQuick
import QtQuick.Layouts

Rectangle {
    id: root
    property string label: ""
    property real value: 0
    signal moved(real v)

    function clamp(v) { return Math.max(0, Math.min(1, v)) }

    implicitHeight: 28
    radius: Theme.radius
    color: Theme.surface
    border.color: Theme.line

    component Captions: Item {
        property color ink
        Label {
            x: 8
            height: parent.height
            text: root.label
            color: parent.ink
        }
        Label {
            x: parent.width - width - 8
            height: parent.height
            text: Math.round(root.value * 100) + "%"
            color: parent.ink
        }
    }

    Captions { anchors.fill: parent; ink: Theme.fg }

    Rectangle {
        width: parent.width * root.clamp(root.value)
        height: parent.height
        radius: Theme.radius
        color: Theme.accent
        clip: true
        Captions { width: root.width; height: root.height; ink: Theme.bg }
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onPressed: e => root.moved(root.clamp(e.x / width))
        onPositionChanged: e => { if (pressed) root.moved(root.clamp(e.x / width)) }
        onWheel: e => root.moved(root.clamp(root.value + (e.angleDelta.y > 0 ? 0.05 : -0.05)))
    }
}
