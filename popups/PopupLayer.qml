import Quickshell
import Quickshell.Wayland
import QtQuick
import qs.core

PanelWindow {
    id: win

    readonly property bool shown: Ui.panel !== "" && Ui.screen === screen

    visible: shown
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    anchors { top: true; bottom: true; left: true; right: true }
    margins.top: Theme.barHeight + Theme.barMargin

    WlrLayershell.namespace: "minimal-popup"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: loader.item && loader.item.wantsKeyboard === true
        ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.OnDemand

    readonly property bool big: Ui.panel === "settings"

    Rectangle { anchors.fill: parent; color: "#000000"; opacity: 0.5; visible: win.big }
    MouseArea { anchors.fill: parent; onClicked: Ui.close() }

    Rectangle {
        id: box
        y: win.big ? Math.max(4, (win.height - height) / 2) : 4
        x: win.big ? (win.width - width) / 2
                   : Math.max(4, Math.min(win.width - width - 4, Ui.anchorX - width / 2))
        width: loader.width + 24
        height: (loader.item ? loader.item.implicitHeight : 0) + 24
        color: Theme.bg
        border.color: Theme.border
        radius: Theme.radius
        focus: true
        Keys.onEscapePressed: Ui.close()

        MouseArea { anchors.fill: parent }

        Loader {
            id: loader
            x: 12
            y: 12
            width: item ? item.panelWidth : 0
            active: win.shown
            source: ({
                about: "About.qml",
                media: "Media.qml",
                control: "ControlCentre.qml",
                power: "Power.qml",
                settings: "Settings.qml"
            })[Ui.panel] ?? ""
        }
    }
}
