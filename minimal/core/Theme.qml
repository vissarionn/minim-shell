pragma Singleton
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import QtQuick

Singleton {
    id: root

    // ---- palettes ----
    readonly property var monochrome: ({
        bg: "#0e0e0e", surface: "#1a1a1a", line: "#2a2a2a", border: "#2a2a2a",
        fg: "#e4e4e4", dim: "#777777", accent: "#e4e4e4", danger: "#e06c6c"
    })
    property var generated: null   // filled by matugen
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

    // ---- metrics and font ----
    readonly property int radius: 2
    readonly property int barHeight: 28
    readonly property int fontSize: 11   // Departure Mono is crispest at 11px
    readonly property int gap: 8

    readonly property var fontChoices: ["JetBrains Mono", "Departure Mono"]
    readonly property string font: {
        // The Nerd Font build of JetBrains Mono registers under another name
        if (settings.font === "JetBrains Mono"
                && Qt.fontFamilies().indexOf("JetBrains Mono") < 0)
            return "JetBrainsMono Nerd Font";
        return settings.font;
    }
    readonly property string fontChoice: settings.font
    function setFont(name) { settings.font = name }

    FileView {
        path: Quickshell.statePath("settings.json")
        blockLoading: true
        printErrors: false
        onAdapterUpdated: writeAdapter()
        JsonAdapter {
            id: settings
            property string font: "JetBrains Mono"
            property string scheme: "monochrome"
            property string wallpaper: ""   // empty = detect
        }
    }

    // ---- adaptive palette ----
    property string status: ""       // last error, shown in the rofi menu
    property string wallKey: ""      // wallpaper path + mtime last processed
    property bool rerun: false

    function setScheme(name) {
        if (name !== "monochrome" && name !== "adaptive") return;
        settings.scheme = name;
        status = "";
        if (name === "adaptive") refresh();
    }
    function refresh() {
        wallKey = "";
        generate();
    }
    function generate() {
        if (scheme !== "adaptive") return;
        if (matugen.running) { rerun = true; return; }
        matugen.exec(["sh", Quickshell.shellPath("scripts/palette.sh"),
                      settings.wallpaper, wallKey]);
    }

    Process {
        id: matugen
        // Output: wallpaper key on line 1, then JSON. Nothing if unchanged.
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

    // Notice wallpaper changes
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

    // ---- Hyprland window borders follow the shell ----
    onPaletteChanged: borderSync.restart()

    function rgba(c) {
        const hex = String(c);
        return /^#[0-9a-fA-F]{6}$/.test(hex) ? `rgba(${hex.slice(1)}ff)` : null;
    }

    // Short delay so Hyprland.usingLua is known before the first call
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
    // A config reload restores your own colours, so put ours back
    Connections {
        target: Hyprland
        function onRawEvent(event) {
            if (event.name === "configreloaded") borderSync.restart();
        }
    }

    // ---- qs -c minimal ipc call theme <function> ----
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
            return [root.bg, root.fg, root.accent, root.border].map(String).join(" ")
                   + "\n" + root.font;
        }
    }
}
