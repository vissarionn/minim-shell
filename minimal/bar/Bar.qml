import Quickshell
import Quickshell.Services.Mpris
import Quickshell.Wayland
import QtQuick
import qs.core

PanelWindow {
    id: bar

    anchors { top: true; left: true; right: true }
    implicitHeight: Theme.barHeight
    color: Theme.bg
    WlrLayershell.namespace: "minimal-bar"

    readonly property var player: {
        const list = Mpris.players.values;
        return list.find(p => p.isPlaying) ?? list[0] ?? null;
    }

    SystemClock { id: clock; precision: SystemClock.Minutes }

    Row {
        id: left
        anchors { left: parent.left; leftMargin: 4; verticalCenter: parent.verticalCenter }
        spacing: Theme.gap

        Button {
            text: "sys"
            active: Ui.panel === "about" && Ui.screen === bar.screen
            onClicked: Ui.toggle("about", bar.screen)
        }
        Workspaces {
            anchors.verticalCenter: parent.verticalCenter
            screen: bar.screen
        }
    }

    Label {
        readonly property var win: ToplevelManager.activeToplevel
        anchors.centerIn: parent
        // Stay clear of both sides
        width: Math.min(implicitWidth,
                        Math.max(0, bar.width - 2 * Math.max(left.width, right.width) - 32))
        text: win && win.activated ? win.title : ""
    }

    Row {
        id: right
        anchors { right: parent.right; rightMargin: 8; verticalCenter: parent.verticalCenter }
        spacing: Theme.gap

        Button {
            visible: bar.player !== null
            width: Math.min(implicitWidth, 220)
            text: bar.player
                  ? (bar.player.isPlaying ? "> " : "|| ") + (bar.player.trackTitle || bar.player.identity)
                  : ""
            active: Ui.panel === "media" && Ui.screen === bar.screen
            onClicked: Ui.toggle("media", bar.screen)
        }
        Button {
            text: "ctl"
            active: Ui.panel === "control" && Ui.screen === bar.screen
            onClicked: Ui.toggle("control", bar.screen)
        }
        Button {
            text: "pwr"
            active: Ui.panel === "power" && Ui.screen === bar.screen
            onClicked: Ui.toggle("power", bar.screen)
        }
        Label {
            anchors.verticalCenter: parent.verticalCenter
            text: Qt.formatDateTime(clock.date, "HH:mm  ddd d MMM")
        }
    }

    Rectangle {
        anchors { left: parent.left; right: parent.right; bottom: parent.bottom }
        height: 1
        color: Theme.border
    }
}
