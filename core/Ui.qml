pragma Singleton
import Quickshell
import QtQuick

Singleton {
    property string panel: ""
    property var screen: null
    property real anchorX: 0
    property bool caffeine: false

    function toggle(name, onScreen, x) {
        if (x !== undefined) anchorX = x;
        if (panel === name && screen === onScreen) {
            close();
        } else {
            screen = onScreen;
            panel = name;
        }
    }
    function close() { panel = "" }
}
