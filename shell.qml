//@ pragma UseQApplication
import Quickshell
import QtQuick
import qs.bar
import qs.popups

ShellRoot {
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
