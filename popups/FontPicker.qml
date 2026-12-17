import QtQuick
import QtQuick.Layouts
import qs.core

ColumnLayout {
    id: root
    property bool open: false
    signal toggleOpen()
    signal picked()
    spacing: 4

    readonly property var matches: {
        if (!open) return [];
        const all = Qt.fontFamilies();
        const house = ["JetBrains Mono", "JetBrainsMono Nerd Font", "Departure Mono"]
            .filter(f => all.includes(f));
        const q = search.text.toLowerCase();
        return house.concat(all.filter(f => !house.includes(f)))
                    .filter(f => f.toLowerCase().includes(q));
    }

    function choose(name) {
        Theme.setFont(name);
        picked();
    }

    RowLayout {
        Layout.fillWidth: true
        Label { text: "font"; color: Theme.dim; Layout.fillWidth: true }
        Button {
            Layout.maximumWidth: 220
            text: Theme.font + (root.open ? "  -" : "  +")
            onClicked: root.toggleOpen()
        }
    }

    Rectangle {
        Layout.fillWidth: true
        implicitHeight: 26
        visible: root.open
        color: Theme.surface
        border.color: Theme.line
        radius: Theme.radius

        TextInput {
            id: search
            anchors { fill: parent; leftMargin: 6; rightMargin: 6 }
            verticalAlignment: TextInput.AlignVCenter
            clip: true
            color: Theme.fg
            font.family: Theme.font
            font.pixelSize: Theme.fontSize
            onVisibleChanged: if (visible) { text = ""; forceActiveFocus() }
            onAccepted: if (root.matches.length > 0) root.choose(root.matches[0])

            Label {
                anchors.fill: parent
                visible: search.text === ""
                color: Theme.dim
                text: "search fonts"
            }
        }
    }

    ListView {
        Layout.fillWidth: true
        implicitHeight: Math.min(contentHeight, 154)
        visible: root.open
        clip: true
        model: root.matches
        delegate: Button {
            required property string modelData
            width: ListView.view.width
            align: Text.AlignLeft
            text: modelData
            active: modelData === Theme.font
            onClicked: root.choose(modelData)
        }
    }
}
