import QtQuick
import QtQuick.Layouts
import qs.core

RowLayout {
    id: root
    readonly property int panelWidth: 560
    spacing: 16

    property string page: "bar"
    property string selected: ""

    readonly property var names: ({
        sys: "sys", wkspc: "wkspc", window: "current_window", bat: "bat",
        music: "music", ctl: "ctl", pwr: "pwr", time: "t&d"
    })
    readonly property var zoneNames: ({ left: "left", center: "centre", right: "right" })

    component Heading: Label { color: Theme.dim }
    component Choice: Button {
        border.width: active ? 0 : 1
        border.color: Theme.line
    }

    ColumnLayout {
        Layout.preferredWidth: 100
        Layout.maximumWidth: 100
        Layout.alignment: Qt.AlignTop
        spacing: 4
        Heading { text: "settings" }
        Repeater {
            model: ["bar", "appearance"]
            Button {
                required property string modelData
                Layout.fillWidth: true
                align: Text.AlignLeft
                text: modelData
                active: root.page === modelData
                onClicked: root.page = modelData
            }
        }
    }

    Rectangle { Layout.fillHeight: true; implicitWidth: 1; color: Theme.line }

    ColumnLayout {
        visible: root.page === "bar"
        Layout.fillWidth: true
        Layout.alignment: Qt.AlignTop
        spacing: Theme.gap

        Heading { text: "position" }
        Row {
            spacing: 4
            Choice {
                text: "attached"
                active: !Theme.detached
                onClicked: Theme.setDetached(false)
            }
            Choice {
                text: "detached"
                active: Theme.detached
                onClicked: Theme.setDetached(true)
            }
        }

        Heading { text: "elements: click one, then move it"; Layout.topMargin: 8 }
        Repeater {
            model: Theme.zones
            Rectangle {
                id: zoneBox
                required property string modelData
                Layout.fillWidth: true
                implicitHeight: Math.max(34, chips.height + 8)
                radius: Theme.radius
                color: Theme.surface

                Label {
                    x: 8
                    height: parent.height
                    color: Theme.dim
                    text: root.zoneNames[zoneBox.modelData]
                }
                Flow {
                    id: chips
                    x: 64
                    y: 6
                    width: parent.width - 70
                    spacing: 4
                    Repeater {
                        model: Theme.layout[zoneBox.modelData]
                        Choice {
                            required property string modelData
                            text: root.names[modelData]
                            active: root.selected === modelData
                            onClicked: root.selected = modelData
                        }
                    }
                }
            }
        }

        RowLayout {
            Layout.fillWidth: true
            enabled: root.selected !== ""
            opacity: enabled ? 1 : 0.4
            spacing: 4
            Choice { text: "<"; onClicked: Theme.shiftItem(root.selected, -1) }
            Choice { text: ">"; onClicked: Theme.shiftItem(root.selected, 1) }
            Item { Layout.fillWidth: true }
            Heading { text: "move to" }
            Repeater {
                model: Theme.zones
                Choice {
                    required property string modelData
                    text: root.zoneNames[modelData]
                    onClicked: Theme.moveItem(root.selected, modelData)
                }
            }
        }
        Button {
            Layout.alignment: Qt.AlignRight
            text: "reset order"
            textColor: Theme.dim
            onClicked: Theme.resetLayout()
        }
    }

    ColumnLayout {
        visible: root.page === "appearance"
        Layout.fillWidth: true
        Layout.alignment: Qt.AlignTop
        spacing: Theme.gap

        Heading { text: "border radius" }
        Row {
            spacing: 4
            Repeater {
                model: [0, 2, 4, 8, 12]
                Choice {
                    required property int modelData
                    text: modelData + "px"
                    active: Theme.radius === modelData
                    onClicked: Theme.setRadius(modelData)
                }
            }
        }

        Heading { text: "bar labels"; Layout.topMargin: 8 }
        Row {
            spacing: 4
            Choice {
                text: "text"
                active: !Theme.glyphMode
                onClicked: Theme.setGlyphs(false)
            }
            Choice {
                text: "glyph"
                active: Theme.glyphMode
                onClicked: Theme.setGlyphs(true)
            }
        }
        Label {
            Layout.fillWidth: true
            visible: Theme.glyphMode && Theme.iconFont === ""
            text: "no Nerd Font found: install one, then restart the shell"
            color: Theme.danger
            wrapMode: Text.Wrap
        }
    }
}
