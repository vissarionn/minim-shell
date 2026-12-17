# minim-shell

a shell for hyprland that does everything you'd want it to while staying out of your way

text mode preview:

![Preview](preview-text.png)

glyph mode preview:

![Preview](preview-glyphs.png)

## pre-requisites

- quickshell 0.3.0 or newer, hyprland
- networkmanager (wi-fi), bluez (bluetooth), pipewire + wireplumber
- upower (battery percentage)
- brightnessctl (brightness), hyprlock (lock button)
- jetbrains mono and/or departure mono (https://departuremono.com)

## colour schemes

extra needs: rofi (2.0+, or rofi-wayland) and matugen.

switch with the control centre buttons, or open the rofi menu (its `rofi` button, or a bind):

```lua
-- hyprland.lua
hl.bind("SUPER + T", hl.dsp.exec_cmd("sh ~/.config/quickshell/minim-shell/scripts/theme-menu.sh"))
```

- adaptive color scheme only works with awww, swww, and hyprpaper, checked every 5s.
- other wallpaper tool:

```bash
sh ~/.config/quickshell/minim-shell/scripts/theme-menu.sh wallpaper /path/to/image
```

  (no path = auto again).
- hyprland window borders are set in both schemes and override your config's colours. to stop that, delete the `borderSync` timer body in `core/Theme.qml`.

> **note:** the adaptive color scheme only works with awww, swww, and hyprpaper. if something goes wrong, the reason is shown in red in the control centre. these help narrow it down:
>
> ```bash
> sh ~/.config/quickshell/minim-shell/scripts/palette.sh   # should print a palette
> sh ~/.config/quickshell/minim-shell/scripts/theme-menu.sh
> qs log -c minim-shell
> ```

## settings

control centre - settings: attached or detached bar, element order, corner radius, text or glyph mode. glyph mode needs a nerd font (the "symbols nerd font" package is enough). caffeine blocks hypridle and other idle daemons until turned off.

## app launcher

`scripts/launcher.sh` is a rofi launcher that follows the shell's colours, font and radius. app icons show in glyph mode. running it again closes it.

```lua
-- hyprland.lua
hl.bind("SUPER + D", hl.dsp.exec_cmd("sh ~/.config/quickshell/minim-shell/scripts/launcher.sh"))
```

## install

```bash
mkdir -p ~/.config/quickshell
cp -r minim-shell ~/.config/quickshell/
qs -c minim-shell
```

autostart, lua config (`hyprland.lua`):

```lua
hl.on("hyprland.start", function() hl.exec_cmd("qs -c minim-shell") end)
```

stop any other bar (waybar etc.) first. colours and sizes live in `core/Theme.qml`.

## known limits

- bluetooth devices that ask for a pin need bluetoothctl or blueman to pair.
- enterprise and wep wi-fi need nmtui.
- under uwsm, change the logout action in `popups/Power.qml` to `uwsm stop`.
