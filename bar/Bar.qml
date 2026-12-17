import Quickshell
import Quickshell.Services.Mpris
import Quickshell.Services.UPower
import Quickshell.Wayland
import QtQuick
import qs.core

PanelWindow {
    id: bar

    anchors { top: true; left: true; right: true }
    margins.top: Theme.barMargin
    margins.left: Theme.barMargin
    margins.right: Theme.barMargin
    implicitHeight: Theme.barHeight
    color: "transparent"
    WlrLayershell.namespace: "minimal-bar"

    IdleInhibitor { window: bar; enabled: Ui.caffeine }

    readonly property var player: {
        const list = Mpris.players.values;
        return list.find(p => p.isPlaying) ?? list[0] ?? null;
    }
    readonly property var battery: UPower.displayDevice
    readonly property date now: clock.date

    SystemClock { id: clock; precision: SystemClock.Minutes }

    Rectangle {
        anchors.fill: parent
        color: Theme.bg
        radius: Theme.detached ? Theme.radius : 0
        border.width: Theme.detached ? 1 : 0
        border.color: Theme.border
    }
    Rectangle {
        visible: !Theme.detached
        anchors { left: parent.left; right: parent.right; bottom: parent.bottom }
        height: 1
        color: Theme.border
    }

    component Zone: Row {
        id: zone
        property string name
        property var panelWindow
        property real titleWidth: 240
        height: parent.height
        spacing: Theme.gap

        Repeater {
            model: Theme.layout[zone.name]
            BarItem {
                required property string modelData
                key: modelData
                bar: zone.panelWindow
                maxTitleWidth: zone.titleWidth
            }
        }
    }
    Zone {
        id: leftZone
        name: "left"
        panelWindow: bar
        anchors { left: parent.left; leftMargin: 4 }
    }
    Zone {
        name: "center"
        panelWindow: bar
        anchors.horizontalCenter: parent.horizontalCenter
        titleWidth: Math.max(0, bar.width - 2 * Math.max(leftZone.width, rightZone.width)
                                - 32 - 90 * (Theme.layout.center.length - 1))
    }
    Zone {
        id: rightZone
        name: "right"
        panelWindow: bar
        anchors { right: parent.right; rightMargin: 4 }
    }
}
