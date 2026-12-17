import Quickshell.Hyprland
import QtQuick
import qs.core

Row {
    id: root
    property var screen
    spacing: 2

    readonly property var monitor: Hyprland.monitorFor(screen)
    readonly property int count: Math.max(5, ...Hyprland.workspaces.values.map(w => w.id))

    // Hyprland 0.55+ can run a Lua config, which changes dispatch syntax
    function goTo(id) {
        Hyprland.dispatch(Hyprland.usingLua
            ? `hl.dsp.focus({ workspace = ${id} })`
            : `workspace ${id}`);
    }

    Repeater {
        model: root.count
        Button {
            required property int index
            readonly property int wsId: index + 1
            readonly property bool occupied: Hyprland.workspaces.values.some(w => w.id === wsId)

            implicitWidth: 20
            implicitHeight: 20
            text: wsId
            textColor: occupied ? Theme.fg : Theme.dim
            active: root.monitor?.activeWorkspace?.id === wsId
            onClicked: root.goTo(wsId)
        }
    }
}
