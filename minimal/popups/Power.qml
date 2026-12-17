import Quickshell
import Quickshell.Hyprland
import QtQuick
import QtQuick.Layouts
import qs.core

ColumnLayout {
    id: root
    readonly property int panelWidth: 140
    spacing: 2

    property string armed: ""   // action waiting for a second click

    function run(name) {
        if (name === "lock")
            Quickshell.execDetached(["sh", "-c", "pidof hyprlock || hyprlock"]);
        else if (name === "suspend")
            Quickshell.execDetached(["systemctl", "suspend"]);
        else if (name === "logout")
            Hyprland.dispatch(Hyprland.usingLua ? "hl.dsp.exit()" : "exit");
        else if (name === "reboot")
            Quickshell.execDetached(["systemctl", "reboot"]);
        else
            Quickshell.execDetached(["systemctl", "poweroff"]);
        Ui.close();
    }

    Timer { id: disarm; interval: 3000; onTriggered: root.armed = "" }

    Repeater {
        model: ["lock", "suspend", "logout", "reboot", "shutdown"]
        Button {
            required property string modelData
            readonly property bool risky: ["logout", "reboot", "shutdown"].includes(modelData)

            Layout.fillWidth: true
            text: root.armed === modelData ? "confirm?" : modelData
            textColor: root.armed === modelData ? Theme.danger : Theme.fg
            onClicked: {
                if (risky && root.armed !== modelData) {
                    root.armed = modelData;
                    disarm.restart();
                } else {
                    root.run(modelData);
                }
            }
        }
    }
}
