import Quickshell.Services.UPower
import Quickshell.Wayland
import QtQuick
import qs.core

Item {
    id: slot
    property string key
    property var bar
    property real maxTitleWidth: 240

    readonly property bool shown:
        key === "music" ? bar.player !== null
        : key === "bat" ? bar.battery.ready && bar.battery.isLaptopBattery
        : true

    visible: shown
    width: loader.item ? loader.item.width : 0
    height: parent ? parent.height : Theme.barHeight

    function open(panel) {
        const x = slot.mapToItem(null, slot.width / 2, 0).x + Theme.barMargin;
        Ui.toggle(panel, bar.screen, x);
    }
    function isOpen(panel) { return Ui.panel === panel && Ui.screen === bar.screen }

    Loader {
        id: loader
        anchors.verticalCenter: parent.verticalCenter
        active: slot.shown
        sourceComponent: ({
            sys: sys, wkspc: wkspc, window: title, bat: bat,
            music: music, ctl: ctl, pwr: pwr, time: time
        })[slot.key]
    }

    Component {
        id: sys
        BarButton {
            text: Theme.glyphs ? "" : "sys"
            icon: Theme.glyphs ? "\uf05a" : ""
            active: slot.isOpen("about")
            onClicked: slot.open("about")
        }
    }
    Component {
        id: wkspc
        Workspaces { screen: slot.bar.screen }
    }
    Component {
        id: title
        Label {
            readonly property var win: ToplevelManager.activeToplevel
            width: Math.min(implicitWidth, slot.maxTitleWidth)
            text: win && win.activated ? win.title : ""
        }
    }
    Component {
        id: bat
        BarButton {
            readonly property int percent: Math.round(slot.bar.battery.percentage * 100)
            readonly property bool charging: slot.bar.battery.state === UPowerDeviceState.Charging
            readonly property string level:
                ["\uf244", "\uf243", "\uf242", "\uf241", "\uf240"][Math.round(Math.min(100, percent) / 25)]

            interactive: false
            icon: Theme.glyphs ? (charging ? "\uf0e7 " : "") + level : ""
            text: Theme.glyphs ? percent + "%" : "bat " + percent + "%" + (charging ? "+" : "")
            textColor: percent <= 20 && !charging ? Theme.danger : Theme.fg
        }
    }
    Component {
        id: music
        BarButton {
            readonly property var player: slot.bar.player
            readonly property bool playing: player?.isPlaying ?? false
            maxTextWidth: 180
            icon: Theme.glyphs ? (playing ? "\uf04b" : "\uf04c") : ""
            text: (Theme.glyphs ? "" : playing ? "> " : "|| ")
                  + (player ? player.trackTitle || player.identity : "")
            active: slot.isOpen("media")
            onClicked: slot.open("media")
        }
    }
    Component {
        id: ctl
        BarButton {
            text: Theme.glyphs ? "" : "ctl"
            icon: Theme.glyphs ? "\uf1de" : ""
            active: slot.isOpen("control")
            onClicked: slot.open("control")
        }
    }
    Component {
        id: pwr
        BarButton {
            text: Theme.glyphs ? "" : "pwr"
            icon: Theme.glyphs ? "\uf011" : ""
            active: slot.isOpen("power")
            onClicked: slot.open("power")
        }
    }
    Component {
        id: time
        BarButton {
            interactive: false
            icon: Theme.glyphs ? "\uf017" : ""
            text: Qt.formatDateTime(slot.bar.now, "HH:mm  ddd d MMM")
        }
    }
}
