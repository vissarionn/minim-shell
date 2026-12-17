import Quickshell.Networking
import QtQuick
import QtQuick.Layouts
import qs.core

ColumnLayout {
    id: root
    property bool open: false
    signal toggleOpen()
    spacing: 4

    readonly property var device: Networking.devices.values.find(d => d.type === DeviceType.Wifi) ?? null
    readonly property var networks: device
        ? [...device.networks.values].sort((a, b) =>
              (b.connected - a.connected) || (b.signalStrength - a.signalStrength))
        : []
    readonly property var current: networks.find(n => n.connected) ?? null

    property var target: null       // network we are acting on
    property bool askingPassword: false
    property string status: ""

    function pick(net) {
        target = net;
        askingPassword = false;
        status = "";
        if (net.connected) {
            net.disconnect();
        } else if (net.known || net.security === WifiSecurityType.Open
                   || net.security === WifiSecurityType.Owe) {
            net.connect();
        } else if ([WifiSecurityType.WpaPsk, WifiSecurityType.Wpa2Psk,
                    WifiSecurityType.Sae].includes(net.security)) {
            askingPassword = true;
        } else {
            status = "enterprise/WEP: set up with nmtui";
        }
    }

    function submit() {
        if (!target || password.text.length < 8) {
            status = "password needs 8+ characters";
            return;
        }
        status = "connecting...";
        target.connectWithPsk(password.text);
        password.text = "";
        askingPassword = false;
    }

    Connections {
        target: root.target
        function onConnectionFailed(reason) {
            root.status = "connection failed, try again";
            root.askingPassword = true;
        }
        function onConnectedChanged() {
            if (root.target.connected) root.status = "";
        }
    }

    // Scan only while the list is showing
    Binding {
        when: root.device !== null
        target: root.device
        property: "scannerEnabled"
        value: root.open && Networking.wifiEnabled
    }
    Component.onDestruction: if (device) device.scannerEnabled = false

    onOpenChanged: if (!open) { askingPassword = false; status = "" }

    RowLayout {
        Layout.fillWidth: true
        Button {
            Layout.fillWidth: true
            align: Text.AlignLeft
            text: (root.open ? "- " : "+ ") + "wifi"
                  + (root.current ? ": " + root.current.name : "")
            onClicked: root.toggleOpen()
        }
        Button {
            text: Networking.wifiEnabled ? "on" : "off"
            active: Networking.wifiEnabled
            onClicked: Networking.wifiEnabled = !Networking.wifiEnabled
        }
    }

    ListView {
        Layout.fillWidth: true
        implicitHeight: Math.min(contentHeight, 176)
        visible: root.open && Networking.wifiEnabled
        clip: true
        model: root.networks
        delegate: Button {
            required property var modelData
            width: ListView.view.width
            align: Text.AlignLeft
            text: modelData.name + "  " + Math.round(modelData.signalStrength * 100) + "%"
                  + (modelData.connected ? "  [connected]"
                     : modelData.stateChanging ? "  ..." : "")
            onClicked: root.pick(modelData)
        }
    }

    // Lives outside the list so a rescan can't wipe what you're typing
    Rectangle {
        Layout.fillWidth: true
        implicitHeight: 26
        visible: root.open && root.askingPassword
        color: Theme.surface
        border.color: Theme.line
        radius: Theme.radius

        TextInput {
            id: password
            anchors { fill: parent; leftMargin: 6; rightMargin: 6 }
            verticalAlignment: TextInput.AlignVCenter
            clip: true
            echoMode: TextInput.Password
            color: Theme.fg
            font.family: Theme.font
            font.pixelSize: Theme.fontSize
            onVisibleChanged: if (visible) { text = ""; forceActiveFocus() }
            onAccepted: root.submit()

            Label {
                anchors.fill: parent
                visible: password.text === ""
                color: Theme.dim
                text: "password for " + (root.target?.name ?? "") + ", then enter"
            }
        }
    }

    Label {
        Layout.fillWidth: true
        visible: root.open && root.status !== ""
        text: root.status
        color: Theme.dim
    }
}
