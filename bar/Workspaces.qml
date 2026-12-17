import Quickshell.Hyprland
import QtQuick
import qs.core

Row {
    id: root
    property var screen
    spacing: 2

    readonly property var monitor: Hyprland.monitorFor(screen)
    readonly property int count: Math.max(5, ...Hyprland.workspaces.values.map(w => w.id))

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
            text: !Theme.glyphs ? wsId : active ? "\uf111" : occupied ? "\uf192" : "\uf10c"
            fontFamily: Theme.glyphs ? Theme.iconFont : Theme.font
            textColor: occupied ? Theme.fg : Theme.dim
            active: root.monitor?.activeWorkspace?.id === wsId
            onClicked: root.goTo(wsId)
        }
    }
}
