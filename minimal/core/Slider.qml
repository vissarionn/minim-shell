import QtQuick
import QtQuick.Layouts

RowLayout {
    id: root
    property string label: ""
    property real value: 0      // 0..1
    signal moved(real v)
    spacing: Theme.gap

    function clamp(v) { return Math.max(0, Math.min(1, v)) }

    Label { text: root.label; color: Theme.dim; Layout.preferredWidth: 28 }

    Item {
        Layout.fillWidth: true
        implicitHeight: 18
        Rectangle {
            id: track
            anchors.verticalCenter: parent.verticalCenter
            width: parent.width
            height: 6
            radius: Theme.radius
            color: Theme.line
            Rectangle {
                width: parent.width * root.clamp(root.value)
                height: parent.height
                radius: Theme.radius
                color: Theme.accent
            }
        }
        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onPressed: e => root.moved(root.clamp(e.x / width))
            onPositionChanged: e => { if (pressed) root.moved(root.clamp(e.x / width)) }
            onWheel: e => root.moved(root.clamp(root.value + (e.angleDelta.y > 0 ? 0.05 : -0.05)))
        }
    }

    Label {
        text: Math.round(root.value * 100) + "%"
        horizontalAlignment: Text.AlignRight
        Layout.preferredWidth: 34
    }
}
