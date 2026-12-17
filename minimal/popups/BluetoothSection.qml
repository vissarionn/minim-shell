import Quickshell.Bluetooth
import QtQuick
import QtQuick.Layouts
import qs.core

ColumnLayout {
    id: root
    property bool open: false
    signal toggleOpen()
    spacing: 4

    readonly property var adapter: Bluetooth.defaultAdapter
    readonly property bool on: adapter?.enabled ?? false
    readonly property var devices: adapter
        ? [...adapter.devices.values]
              .filter(d => d.paired || d.deviceName !== "")   // hide nameless beacons
              .sort((a, b) => (b.connected - a.connected) || (b.paired - a.paired)
                              || a.name.localeCompare(b.name))
        : []
    property var target: null

    function pick(dev) {
        if (dev.connected) {
            dev.disconnect();
        } else if (dev.paired) {
            dev.connect();
        } else {
            target = dev;
            dev.pair();
        }
    }

    // Once pairing succeeds, trust and connect
    Connections {
        target: root.target
        function onPairedChanged() {
            if (!root.target.paired) return;
            root.target.trusted = true;
            root.target.connect();
        }
    }

    function scan(enable) {
        if (adapter && adapter.enabled && adapter.discovering !== enable)
            adapter.discovering = enable;
    }
    onOpenChanged: scan(open)
    onOnChanged: scan(open)
    Component.onDestruction: scan(false)

    RowLayout {
        Layout.fillWidth: true
        Button {
            Layout.fillWidth: true
            align: Text.AlignLeft
            text: (root.open ? "- " : "+ ") + "bluetooth"
            onClicked: root.toggleOpen()
        }
        Button {
            text: root.on ? "on" : "off"
            active: root.on
            onClicked: if (root.adapter) root.adapter.enabled = !root.adapter.enabled
        }
    }

    ListView {
        Layout.fillWidth: true
        implicitHeight: Math.min(contentHeight, 176)
        visible: root.open && root.on
        clip: true
        model: root.devices
        delegate: Button {
            required property var modelData
            width: ListView.view.width
            align: Text.AlignLeft
            text: modelData.name
                  + (modelData.connected ? "  [connected]"
                     : modelData.pairing ? "  pairing..."
                     : modelData.paired ? "  [paired]" : "")
            onClicked: root.pick(modelData)
        }
    }
}
