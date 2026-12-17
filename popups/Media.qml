import Quickshell.Services.Mpris
import QtQuick
import QtQuick.Layouts
import qs.core

ColumnLayout {
    id: root
    readonly property int panelWidth: 260
    spacing: Theme.gap

    readonly property var player: {
        const list = Mpris.players.values;
        return list.find(p => p.isPlaying) ?? list[0] ?? null;
    }

    Label {
        Layout.fillWidth: true
        text: root.player ? (root.player.trackTitle || "unknown track") : "nothing playing"
    }
    Label {
        Layout.fillWidth: true
        visible: text !== ""
        text: root.player?.trackArtist ?? ""
        color: Theme.dim
    }
    RowLayout {
        Layout.alignment: Qt.AlignHCenter
        visible: root.player !== null
        Button { text: "<<"; onClicked: if (root.player.canGoPrevious) root.player.previous() }
        Button {
            text: root.player?.isPlaying ? "pause" : "play"
            onClicked: if (root.player.canTogglePlaying) root.player.togglePlaying()
        }
        Button { text: ">>"; onClicked: if (root.player.canGoNext) root.player.next() }
    }
}
