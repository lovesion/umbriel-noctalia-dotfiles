[English](README.en.md) · [简体中文](README.md)

# umbriel-noctalia-dotfiles

A daily-driver [Umbriel](https://docs.noctalia.dev/umbriel/) +
[Noctalia](https://noctalia.dev/) desktop setup: two bars, keybinds migrated
from labwc, wofi window menus, and a couple of helpers for running WeChat/QQ as
native Wayland clients.

This is not an installer and not a full system image. It is the configuration I
actually run, sanitized and published as-is. Binaries, fonts, wallpapers, and
third-party plugins are not vendored.

Tested on Arch / CachyOS with Umbriel `0.1.0.r1813` and Noctalia `5.6.0`.

## What's inside

```
config/umbriel/config.toml       compositor config: environment, keybinds, window/layer rules
config/umbriel/outputs.toml.example  display example (edit per machine)
config/noctalia/config.toml      Noctalia static config (notification filters, plugin settings)
config/noctalia/settings.toml    Noctalia bar/theme/plugin state (sanitized)
config/wofi/                     styles for the Alt+F2 / Alt+F3 menus
bin/runmenu                      wofi run menu; press again to toggle
bin/winmenu                      wofi window menu, anchored to the target window
bin/xwayland-app-toggle          show/hide WeChat/QQ: minimize, tray Activate, launch on demand
bin/toggle-wechat, toggle-qq     two entry points for the script above
docs/keybinds.md                 keybind table
install.sh                       copy into $HOME, substitute @HOME@, back up first
```

## Install

```bash
git clone https://github.com/lovesion/umbriel-noctalia-dotfiles.git
cd umbriel-noctalia-dotfiles
./install.sh --dry-run     # see which files would be written
./install.sh
```

Log out of the Noctalia session first: it keeps `settings.toml` in memory and
will write it back over anything installed while it is running. The script
refuses if it sees a `noctalia` process.

Three steps remain after installing:

1. Edit `~/.config/umbriel/outputs.toml`. The example assumes `eDP-1` and
   2560x1600@165; your connector name and modes are almost certainly different.
   Check with `umbriel outputs`.
2. Review the keybind lines that contain `@HOME@` (already substituted during
   install); delete the WeChat/QQ entries if you do not use those apps.
3. Install the fonts and cursor you actually use. The repo ships no binaries.

For the first login, keep a TTY handy (`Ctrl+Alt+F2`). If the config is wrong,
`umbriel config validate` points at the line.

## Dependencies

| Purpose | Package / program |
| --- | --- |
| Compositor | `umbriel`, optionally `umbriel-settings` |
| Desktop shell | `noctalia`, optionally `noctalia-greeter` |
| Bar plugins | `umbriel-companion`, `umbriel-displays`, `umbriel-settings`, `screen_recorder`, `lyrics`, `super-caffeine`, `dropkitty`, `stdout`, `file-search`, `cmd-runner` |
| Terminal / file manager | `kitty`, `luciole` (or anything else) |
| Menus | `wofi`, `jq` (`winmenu` parses `umbriel windows -j`) |
| Toggle scripts | `python3`, `xdotool`, `dbus-send` |
| Input method | `fcitx5` (the config sets fcitx Qt/GTK variables; remove if unused) |
| Fonts / cursor | `noto-fonts`, `bibata-cursor-theme`; pick your own monospace font |

Install plugins from Noctalia's plugin store; the `[plugins]` section only
enables them and lists sources.

## Design notes

**Two bars.** The top bar is state (workspaces, active window, media, lyrics,
tray); the bottom bar is tasks and resources (CPU/RAM/network, taskbar). The top
bar reserves a `dead_zone` for the wheel, so `Mod+wheel` still switches
workspaces while the pointer is over the bar.

**Keybinds are migrated, not defaults.** Once `[keybinds]` exists it replaces
the entire built-in set, so common binds must be listed explicitly.
`Mod+Shift+R` is deliberately remapped from "cycle window width" to "reload
config" to match labwc muscle memory; width cycling moved to `Mod+R` /
`Mod+Equal`.

**Window rules cover what clients cannot do.** Wayland clients cannot position
themselves, so kitty's fixed size and top-right position, Noctalia panel sizes,
and picture-in-picture corners live in `[[window_rule]]`. Those numbers are
tuned for 2560x1600 and must change with the screen.

**Two kinds of blur.** Bars and desktop widgets sit on the wallpaper, so they
use the cached wallpaper blur. Notifications, the dock, panels, and OSDs float
over windows and need live blur, so a separate `layer_rule` turns
`blur_optimized` off for them.

**WeChat/QQ run as native Wayland clients.** `bin/xwayland-app-toggle` does not
fake hiding by moving windows off-screen: it sends a real minimize while
visible, and activates the StatusNotifierItem (the same thing as clicking the
tray icon) when withdrawn. WeChat launches with `DISPLAY` removed and
`QT_QPA_PLATFORM=wayland` forced; otherwise the XDG portal never registers its
global shortcut and screenshots fall back to X11 capture, which comes out blank.

## What was sanitized

A public repo should not contain anything that identifies a specific machine or
person. This version:

- Replaces every absolute path with `@HOME@`, substituted by `install.sh`;
- Replaces the monitor model string (panel vendor + model) with a generic
  `eDP-1` example;
- Removes `[location]` (city), the Steam account, and wallpaper/mpvpaper cache
  paths;
- Removes the per-output lockscreen layout (Noctalia rebuilds it);
- Switches the UI font from a local font with WeChat emoji glyphs back to
  `Noto Sans`;
- Turns the proxy block into commented examples without a hard-coded port;
- Ships no tokens, keys, hosts, or usernames.

You can scan it yourself before committing:

```bash
grep -RInE '/home/|@|token|secret|password' . --exclude-dir=.git
```

## Known limitations

- `settings.toml` has `config_version = 20`, matching Noctalia 5.6; fields may
  be rewritten after an upgrade, which is normal.
- Plugin IDs and upstream repos change. If installation fails, check the actual
  ID in the plugin store.
- Bar thickness, `ui_scale = 1.25`, and kitty's 1374x838 are 16:10 high-DPI
  values.
- Only the desktop shell is covered; systemd, kernel parameters, VFIO, and the
  display manager are not here.

## License

MIT. Comments in the config follow the structure of the official Umbriel docs;
the keybinds and rules are my own.
