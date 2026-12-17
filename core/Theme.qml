pragma Singleton
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import QtQuick

Singleton {
    id: root

    readonly property var monochrome: ({
        bg: "#0e0e0e", surface: "#1a1a1a", line: "#2a2a2a", border: "#2a2a2a",
        fg: "#e4e4e4", dim: "#777777", accent: "#e4e4e4", danger: "#e06c6c"
    })
    property var generated: null
    readonly property string scheme: settings.scheme
    readonly property var palette:
        scheme === "adaptive" && generated ? generated : monochrome

    readonly property color bg: palette.bg
    readonly property color surface: palette.surface
    readonly property color line: palette.line
    readonly property color border: palette.border
    readonly property color fg: palette.fg
    readonly property color dim: palette.dim
    readonly property color accent: palette.accent
    readonly property color danger: palette.danger

    readonly property int radius: Math.max(0, Math.min(14, settings.radius))
    readonly property int barHeight: 28
    readonly property int fontSize: 11
    readonly property int gap: 8

    readonly property string font:
        settings.font === "JetBrains Mono"
        && Qt.fontFamilies().indexOf("JetBrains Mono") < 0
            ? "JetBrainsMono Nerd Font" : settings.font
    readonly property string fontChoice: settings.font
    function setFont(name) { settings.font = name }
    function setRadius(px) { settings.radius = px }

    readonly property bool detached: settings.detached
    readonly property int barMargin: detached ? 6 : 0
    function setDetached(on) { settings.detached = on }

    readonly property string iconFont: {
        const all = Qt.fontFamilies();
        return ["Symbols Nerd Font", "Symbols Nerd Font Mono"].find(f => all.includes(f))
            ?? all.find(f => f.includes("Nerd Font")) ?? "";
    }
    readonly property bool glyphMode: settings.glyphs
    readonly property bool glyphs: settings.glyphs && iconFont !== ""
    function setGlyphs(on) { settings.glyphs = on }

    readonly property var zones: ["left", "center", "right"]
    readonly property var defaultLayout: ({
        left: ["sys", "wkspc"],
        center: ["window"],
        right: ["bat", "music", "ctl", "pwr", "time"]
    })
    readonly property var layout: {
        const known = [].concat(...zones.map(z => defaultLayout[z]));
        const seen = [];
        const out = {};
        for (const z of zones)
            out[z] = Array.from(settings.layout?.[z] ?? defaultLayout[z]).filter(k => {
                if (!known.includes(k) || seen.includes(k)) return false;
                seen.push(k);
                return true;
            });
        for (const z of zones)
            out[z] = out[z].concat(defaultLayout[z].filter(k => !seen.includes(k)));
        return out;
    }
    function zoneOf(key) { return zones.find(z => layout[z].includes(key)) }
    function copyLayout() {
        const c = {};
        for (const z of zones) c[z] = layout[z].slice();
        return c;
    }
    function shiftItem(key, step) {
        const c = copyLayout(), list = c[zoneOf(key)];
        const i = list.indexOf(key), j = i + step;
        if (j < 0 || j >= list.length) return;
        list[i] = list[j];
        list[j] = key;
        settings.layout = c;
    }
    function moveItem(key, zone) {
        const from = zoneOf(key);
        if (from === zone) return;
        const c = copyLayout();
        c[from].splice(c[from].indexOf(key), 1);
        c[zone].push(key);
        settings.layout = c;
    }
    function resetLayout() { settings.layout = null }

    FileView {
        path: Quickshell.statePath("settings.json")
        blockLoading: true
        printErrors: false
        onAdapterUpdated: writeAdapter()
        JsonAdapter {
            id: settings
            property string font: "JetBrains Mono"
            property string scheme: "monochrome"
            property string wallpaper: ""
            property int radius: 2
            property bool detached: false
            property bool glyphs: false
            property var layout: null
        }
    }

    property string status: ""
    property string wallKey: ""
    property bool rerun: false

    function setScheme(name) {
        if (name !== "monochrome" && name !== "adaptive") return;
        settings.scheme = name;
        status = "";
        if (name === "adaptive") refresh();
    }
    function refresh() {
        wallKey = "";
        if (matugen.running) rerun = true;
        else generate();
    }
    function generate() {
        if (scheme !== "adaptive") return;
        if (matugen.running) return;
        matugen.exec(["sh", Quickshell.shellPath("scripts/palette.sh"),
                      settings.wallpaper, wallKey]);
    }

    Process {
        id: matugen
        stdout: StdioCollector {
            onStreamFinished: {
                const nl = text.indexOf("\n");
                if (nl < 0) return;
                try {
                    root.generated = JSON.parse(text.slice(nl + 1));
                    root.wallKey = text.slice(0, nl);
                    root.status = "";
                } catch (e) {
                    root.status = "could not read matugen output";
                }
            }
        }
        stderr: StdioCollector {
            onStreamFinished: if (text.trim() !== "") {
                root.status = text.trim();
                console.warn("adaptive palette:", root.status);
            }
        }
        onExited: if (root.rerun) { root.rerun = false; Qt.callLater(root.refresh) }
    }

    Timer {
        interval: 5000
        repeat: true
        running: root.scheme === "adaptive"
        onTriggered: root.generate()
    }
    Component.onCompleted: {
        generate();
        borderSync.restart();
    }

    onPaletteChanged: borderSync.restart()

    function rgba(c) {
        const hex = String(c);
        return /^#[0-9a-fA-F]{6}$/.test(hex) ? `rgba(${hex.slice(1)}ff)` : null;
    }

    Timer {
        id: borderSync
        interval: 300
        onTriggered: {
            const on = root.rgba(root.accent), off = root.rgba(root.line);
            if (!on || !off) return;
            Quickshell.execDetached(Hyprland.usingLua
                ? ["hyprctl", "eval",
                   `hl.config({ general = { col = { active_border = "${on}", inactive_border = "${off}" } } })`]
                : ["hyprctl", "--batch",
                   `keyword general:col.active_border ${on} ; keyword general:col.inactive_border ${off}`]);
        }
    }
    Connections {
        target: Hyprland
        function onRawEvent(event) {
            if (event.name === "configreloaded") borderSync.restart();
        }
    }

    IpcHandler {
        target: "theme"
        function scheme(name: string): void { root.setScheme(name) }
        function current(): string { return root.scheme }
        function refresh(): void { root.refresh() }
        function status(): string { return root.status }
        function wallpaper(path: string): void {
            settings.wallpaper = path;
            root.refresh();
        }
        function colors(): string {
            return [root.bg, root.fg, root.accent, root.border, root.surface, root.dim]
                       .map(String).join(" ")
                   + "\n" + root.font + "\n" + root.radius
                   + "\n" + (root.glyphs ? 1 : 0);
        }
    }
}
