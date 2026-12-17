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

    property string expanded: ""   // "wifi", "bt" or ""
    readonly property bool wantsKeyboard: wifi.askingPassword

    readonly property var sink: Pipewire.defaultAudioSink
    readonly property var source: Pipewire.defaultAudioSource
    PwObjectTracker { objects: [root.sink, root.source] }

    // Brightness: -1 means there is no backlight (or no brightnessctl)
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
        // Throttle writes while dragging; the last value always lands
        interval: 50
        repeat: true
        running: root.pendingBrightness >= 0
        onTriggered: {
            if (setter.running) return;
            setter.exec(["brightnessctl", "--class=backlight", "set", root.pendingBrightness + "%"]);
            root.pendingBrightness = -1;
        }
    }

    // Inline rectangular slider component
    component RectSlider: Rectangle {
        id: control
        property string label: ""
        property real value: 0
        signal moved(real newValue)

        Layout.fillWidth: true
        implicitHeight: 28
        radius: 2
        color: "transparent"
        border.width: 1
        border.color: Theme.line

        // Active fill bar
        Rectangle {
            anchors {
                left: parent.left
                top: parent.top
                bottom: parent.bottom
            }
            width: Math.max(0, Math.min(parent.width, parent.width * control.value))
            radius: 0
            color: Theme.accent ?? Theme.fg
            opacity: 0.25
        }

        // Left label
        Label {
            anchors {
                left: parent.left
                leftMargin: 8
                verticalCenter: parent.verticalCenter
            }
            text: control.label
        }

        // Right percentage readout
        Label {
            anchors {
                right: parent.right
                rightMargin: 8
                verticalCenter: parent.verticalCenter
            }
            color: Theme.dim
            text: Math.round(control.value * 100) + "%"
        }

        MouseArea {
            anchors.fill: parent
            function updateFromX(xPos) {
                const v = Math.max(0, Math.min(1, xPos / width));
                control.moved(v);
            }
            onPressed: mouse => updateFromX(mouse.x)
            onPositionChanged: mouse => { if (pressed) updateFromX(mouse.x); }
        }
    }

    WifiSection {
        id: wifi
        Layout.fillWidth: true
        open: root.expanded === "wifi"
        onToggleOpen: root.expanded = open ? "" : "wifi"
    }
    BluetoothSection {
        id: bt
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

    RectSlider {
        label: "vol"
        value: root.sink?.audio?.volume ?? 0
        onMoved: v => {
            if (!root.sink?.audio) return;
            root.sink.audio.muted = false;
            root.sink.audio.volume = v;
        }
    }

    RectSlider {
        visible: root.brightness >= 0
        label: "bri"
        value: root.brightness
        onMoved: v => {
            const pct = Math.max(1, Math.round(v * 100));   // never fully black
            root.brightness = pct / 100;
            root.pendingBrightness = pct;
        }
    }

    Rectangle { Layout.fillWidth: true; implicitHeight: 1; color: Theme.line }

    RowLayout {
        Layout.fillWidth: true
        Label { text: "colors"; color: Theme.dim; Layout.fillWidth: true }
        Button {
            text: Theme.scheme
            onClicked: {
                Quickshell.execDetached(["sh", Quickshell.shellPath("scripts/theme-menu.sh")]);
                Ui.close();
            }
        }
    }

    RowLayout {
        Layout.fillWidth: true
        Label { text: "font"; color: Theme.dim; Layout.fillWidth: true }
        Repeater {
            model: Theme.fontChoices
            Button {
                required property string modelData
                text: modelData.split(" ")[0].toLowerCase()
                active: Theme.fontChoice === modelData
                onClicked: Theme.setFont(modelData)
            }
        }
        Button {
            readonly property bool isCustom: !Theme.fontChoices.includes(Theme.fontChoice)
            text: isCustom ? Theme.fontChoice.split(" ")[0].toLowerCase() : "custom"
            active: isCustom
            onClicked: {
                Quickshell.execDetached(["sh", Quickshell.shellPath("scripts/font-menu.sh")]);
                Ui.close();
            }
        }
    }
}
