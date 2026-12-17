pragma Singleton
import Quickshell
import QtQuick

// Which popup is open, and on which monitor
Singleton {
    property string panel: ""
    property var screen: null

    function toggle(name, onScreen) {
        if (panel === name && screen === onScreen) {
            close();
        } else {
            screen = onScreen;
            panel = name;
        }
    }
    function close() { panel = "" }
}
