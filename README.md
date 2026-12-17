# minimal: a Quickshell shell for Hyprland (v1)

## Needs
- Quickshell 0.3.0 or newer, Hyprland
- NetworkManager (Wi-Fi), BlueZ (Bluetooth), PipeWire + WirePlumber
- UPower (battery percentage)
- brightnessctl (brightness), hyprlock (lock button)
- JetBrains Mono and/or Departure Mono (https://departuremono.com)

## Colour schemes
Extra needs: rofi (2.0+, or rofi-wayland) and matugen.

Switch with the Control Centre buttons, or open the Rofi menu (its `rofi` button, or a bind):

    -- hyprland.lua
    hl.bind("SUPER + T", hl.dsp.exec_cmd("sh ~/.config/quickshell/minimal/scripts/theme-menu.sh"))
    # hyprland.conf
    bind = SUPER, T, exec, sh ~/.config/quickshell/minimal/scripts/theme-menu.sh

- Adaptive reads the wallpaper from awww, swww, hyprpaper, swaybg or waypaper, every 5s.
- Other wallpaper tool: `theme-menu.sh wallpaper /path/to/image` (no path = auto again).
- Hyprland window borders are set in both schemes and override your config's colours.
  To stop that, delete the `borderSync` timer body in core/Theme.qml.

## If Adaptive does nothing
The reason is shown in red in the Control Centre. These help narrow it down:

    sh ~/.config/quickshell/minimal/scripts/palette.sh   # should print a palette
    sh ~/.config/quickshell/minimal/scripts/theme-menu.sh
    qs log -c minimal

## Settings
Control Centre > settings: attached or detached bar, element order, corner radius,
text or glyph mode. Glyph mode needs a Nerd Font (the "Symbols Nerd Font" package
is enough). Caffeine blocks hypridle and other idle daemons until turned off.

## App launcher
`scripts/launcher.sh` is a Rofi launcher that follows the shell's colours, font and
radius. App icons show in glyph mode. Running it again closes it.

    -- hyprland.lua
    hl.bind("SUPER + D", hl.dsp.exec_cmd("sh ~/.config/quickshell/minimal/scripts/launcher.sh"))
    # hyprland.conf
    bind = SUPER, D, exec, sh ~/.config/quickshell/minimal/scripts/launcher.sh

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
