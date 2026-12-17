# minimal: a Quickshell shell for Hyprland (v1)

## Needs
- Quickshell 0.3.0 or newer, Hyprland
- NetworkManager (Wi-Fi), BlueZ (Bluetooth), PipeWire + WirePlumber
- brightnessctl (brightness), hyprlock (lock button)
- JetBrains Mono and/or Departure Mono (https://departuremono.com)

## Colour schemes
Extra needs: rofi (2.0+, or rofi-wayland) and matugen.

Open the menu from Control Centre > colors, or bind it:

    -- hyprland.lua
    hl.bind("SUPER + T", hl.dsp.exec_cmd("~/.config/quickshell/minimal/scripts/theme-menu.sh"))
    # hyprland.conf
    bind = SUPER, T, exec, ~/.config/quickshell/minimal/scripts/theme-menu.sh

- Adaptive reads the wallpaper from awww, swww or hyprpaper and checks it every 5s.
- Other wallpaper tool: `theme-menu.sh wallpaper /path/to/image` (no path = auto again).
- Hyprland window borders are set in both schemes and override your config's colours.
  To stop that, delete the `borderSync` timer body in core/Theme.qml.

## Install
    mkdir -p ~/.config/quickshell
    cp -r minimal ~/.config/quickshell/
    qs -c minimal

Autostart, Lua config (hyprland.lua):
    hl.on("hyprland.start", function() hl.exec_cmd("qs -c minimal") end)

Autostart, old config (hyprland.conf):
    exec-once = qs -c minimal

Stop any other bar (waybar etc.) first. Colours and sizes live in core/Theme.qml.

## Known limits
- Bluetooth devices that ask for a PIN need bluetoothctl or blueman to pair.
- Enterprise and WEP Wi-Fi need nmtui.
- Under uwsm, change the logout action in popups/Power.qml to `uwsm stop`.
