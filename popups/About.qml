import Quickshell
import Quickshell.Io
import QtQuick
import QtQuick.Layouts
import qs.core

ColumnLayout {
    id: root
    readonly property int panelWidth: 300
    spacing: Theme.gap

    property string host: ""
    property string ram: "..."
    property string cpu: "..."
    property string uptime: "..."
    property var lastCpu: null

    FileView {
        path: "/proc/sys/kernel/hostname"
        onLoaded: root.host = text().trim()
    }
    FileView {
        id: memFile
        path: "/proc/meminfo"
        onLoaded: {
            const t = text();
            const kb = key => Number(t.match(new RegExp(key + ":\\s+(\\d+)"))[1]);
            const total = kb("MemTotal"), used = total - kb("MemAvailable");
            const gib = v => (v / 1048576).toFixed(1);
            root.ram = gib(used) + " / " + gib(total) + " GiB";
        }
    }
    FileView {
        id: statFile
        path: "/proc/stat"
        onLoaded: {
            const n = text().split("\n")[0].trim().split(/\s+/).slice(1, 9).map(Number);
            const total = n.reduce((a, b) => a + b, 0);
            const idle = n[3] + n[4];
            const last = root.lastCpu;
            if (last && total > last.total)
                root.cpu = Math.round(100 * (1 - (idle - last.idle) / (total - last.total))) + "%";
            root.lastCpu = { total: total, idle: idle };
        }
    }
    FileView {
        id: upFile
        path: "/proc/uptime"
        onLoaded: {
            const s = Math.floor(Number(text().split(" ")[0]));
            const d = Math.floor(s / 86400), h = Math.floor(s / 3600) % 24, m = Math.floor(s / 60) % 60;
            root.uptime = (d ? d + "d " : "") + h + "h " + m + "m";
        }
    }
    Timer {
        interval: 1000
        running: true
        repeat: true
        onTriggered: { memFile.reload(); statFile.reload(); upFile.reload() }
    }

    Label { text: "about system"; color: Theme.dim }

    GridLayout {
        columns: 2
        rowSpacing: 4
        columnSpacing: 4
        uniformCellWidths: true
        Layout.fillWidth: true

        Repeater {
            model: ["user", "device", "cpu", "ram", "uptime"]
            Rectangle {
                id: cell
                required property string modelData
                Layout.fillWidth: true
                Layout.columnSpan: modelData === "uptime" ? 2 : 1
                implicitHeight: 44
                radius: Theme.radius
                color: Theme.surface

                Column {
                    anchors { fill: parent; margins: 6 }
                    spacing: 4
                    Label { text: cell.modelData; color: Theme.dim }
                    Label {
                        width: parent.width
                        text: ({
                            user: Quickshell.env("USER"),
                            device: root.host,
                            cpu: root.cpu,
                            ram: root.ram,
                            uptime: root.uptime
                        })[cell.modelData] ?? ""
                    }
                }
            }
        }
    }
}
