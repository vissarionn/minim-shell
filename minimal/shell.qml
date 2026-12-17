//@ pragma UseQApplication
import Quickshell
import QtQuick
import qs.bar
import qs.popups

ShellRoot {
    // One bar and one popup layer per monitor
    Variants {
        model: Quickshell.screens
        Scope {
            id: perScreen
            required property var modelData
            Bar { screen: perScreen.modelData }
            PopupLayer { screen: perScreen.modelData }
        }
    }
}
