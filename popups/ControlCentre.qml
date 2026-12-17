import Quickshell
import Quickshell.Io
import Quickshell.Services.Pipewire
import QtQuick
import QtQuick.Layouts
import qs.core

ColumnLayout {
    id: root
    readonly property int panelWidth: 300
    spacing: Theme.gap

    property string expanded: ""
    readonly property bool wantsKeyboard: wifi.askingPassword || expanded === "font"

    readonly property var sink: Pipewire.defaultAudioSink
    readonly property var source: Pipewire.defaultAudioSource
    PwObjectTracker { objects: [root.sink, root.source] }

    property real brightness: -1
    property int pendingBrightness: -1

    Process {
        running: true
        command: ["brightnessctl", "-m", "--class=backlight"]
        stdout: StdioCollector {
            onStreamFinished: {
                const f = text.split("\n")[0].split(",");
                if (f.length >= 5) root.brightness = parseInt(f[3]) / 100;
            }
        }
    }
    Process { id: setter }
    Timer {
        interval: 50
        repeat: true
        running: root.pendingBrightness >= 0
        onTriggered: {
            if (setter.running) return;
            setter.exec(["brightnessctl", "--class=backlight", "set", root.pendingBrightness + "%"]);
            root.pendingBrightness = -1;
        }
    }

    WifiSection {
        id: wifi
        Layout.fillWidth: true
        open: root.expanded === "wifi"
        onToggleOpen: root.expanded = open ? "" : "wifi"
    }
    BluetoothSection {
        Layout.fillWidth: true
        open: root.expanded === "bt"
        onToggleOpen: root.expanded = open ? "" : "bt"
    }

    RowLayout {
        Layout.fillWidth: true
        Label { text: "mic"; Layout.fillWidth: true }
        Button {
            readonly property bool on: root.source?.audio ? !root.source.audio.muted : false
            text: on ? "on" : "off"
            active: on
            onClicked: if (root.source?.audio) root.source.audio.muted = !root.source.audio.muted
        }
    }

    RowLayout {
        Layout.fillWidth: true
        Label { text: "caffeine"; Layout.fillWidth: true }
        Button {
            text: Ui.caffeine ? "on" : "off"
            active: Ui.caffeine
            onClicked: Ui.caffeine = !Ui.caffeine
        }
    }

    Slider {
        Layout.fillWidth: true
        label: "vol"
        value: root.sink?.audio?.volume ?? 0
        onMoved: v => {
            if (!root.sink?.audio) return;
            root.sink.audio.muted = false;
            root.sink.audio.volume = v;
        }
    }
    Slider {
        Layout.fillWidth: true
        visible: root.brightness >= 0
        label: "bri"
        value: root.brightness
        onMoved: v => {
            const pct = Math.max(1, Math.round(v * 100));
            root.brightness = pct / 100;
            root.pendingBrightness = pct;
        }
    }

    Rectangle { Layout.fillWidth: true; implicitHeight: 1; color: Theme.line }

    RowLayout {
        Layout.fillWidth: true
        Label { text: "colors"; color: Theme.dim; Layout.fillWidth: true }
        Button {
            text: "mono"
            active: Theme.scheme === "monochrome"
            onClicked: Theme.setScheme("monochrome")
        }
        Button {
            text: "adaptive"
            active: Theme.scheme === "adaptive"
            onClicked: Theme.setScheme("adaptive")
        }
        Button {
            text: "rofi"
            onClicked: {
                Quickshell.execDetached(["sh", Quickshell.shellPath("scripts/theme-menu.sh")]);
                Ui.close();
            }
        }
    }
    Label {
        Layout.fillWidth: true
        visible: Theme.scheme === "adaptive" && Theme.status !== ""
        text: Theme.status
        color: Theme.danger
        wrapMode: Text.Wrap
    }

    FontPicker {
        Layout.fillWidth: true
        open: root.expanded === "font"
        onToggleOpen: root.expanded = open ? "" : "font"
        onPicked: root.expanded = ""
    }

    Button {
        Layout.fillWidth: true
        text: "settings"
        onClicked: Ui.toggle("settings", Ui.screen)
    }
}
