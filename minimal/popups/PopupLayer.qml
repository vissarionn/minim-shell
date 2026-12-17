import Quickshell
import Quickshell.Wayland
import QtQuick
import qs.core

// A transparent full-screen layer under the bar: click outside to close
PanelWindow {
    id: win

    readonly property bool shown: Ui.panel !== "" && Ui.screen === screen

    visible: shown
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    anchors { top: true; bottom: true; left: true; right: true }
    margins.top: Theme.barHeight

    WlrLayershell.namespace: "minimal-popup"
    WlrLayershell.layer: WlrLayer.Overlay
    // Grab the keyboard outright only while a password is being typed
    WlrLayershell.keyboardFocus: loader.item && loader.item.wantsKeyboard === true
        ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.OnDemand

    MouseArea { anchors.fill: parent; onClicked: Ui.close() }

    Rectangle {
        id: box
        y: 4
        x: Ui.panel === "about" ? 4 : win.width - width - 4
        width: loader.width + 24
        height: (loader.item ? loader.item.implicitHeight : 0) + 24
        color: Theme.bg
        border.color: Theme.border
        radius: Theme.radius
        focus: true
        Keys.onEscapePressed: Ui.close()

        MouseArea { anchors.fill: parent }   // swallow clicks inside the box

        Loader {
            id: loader
            x: 12
            y: 12
            width: item ? item.panelWidth : 0
            // Only exists while open, so polling and scanning stop on close
            active: win.shown
            source: ({
                about: "About.qml",
                media: "Media.qml",
                control: "ControlCentre.qml",
                power: "Power.qml"
            })[Ui.panel] ?? ""
        }
    }
}
