# Keybinds

`Mod` is `Super`. The table in `config/umbriel/config.toml` replaces Umbriel's
built-in bind set, so anything not listed here does not exist.

## Applications and session

| Binding | Action |
| --- | --- |
| `Mod+Return` | kitty |
| `Mod` | Noctalia launcher |
| `Mod+X` | launcher (second, labwc-style binding) |
| `Mod+E` | luciole file manager |
| `Mod+Q`, `Mod+Shift+Q` | close window |
| `Mod+Shift+R` | reload compositor config |
| `Mod+Escape`, `Mod+Shift+E` | quit session |
| `Mod+Shift+Escape` | toggle shortcuts inhibitor |
| `F12` | dropkitty quick-access terminal |
| `Alt+F2` | wofi run menu (toggle) |
| `Alt+F3` | wofi window menu (toggle) |
| `Alt+Shift+A` | region screenshot |
| `Ctrl+Mod+L` | lock |
| `Ctrl+Alt+S` | start/stop screen recording |
| `Ctrl+Alt+C` | Chrome |
| `Ctrl+Alt+Return` | music player |
| `Ctrl+Alt+W` / `Ctrl+Alt+Z` | show/hide WeChat / QQ (optional examples) |

## Windows and layout

| Binding | Action |
| --- | --- |
| `Mod+Arrows`, `Mod+H/J/K/L` | focus |
| `Mod+Shift+Arrows` | move / swap |
| `Mod+T` | toggle floating |
| `Mod+Shift+T` | focus floating |
| `Mod+P` | pin on top |
| `Mod+M` | maximize to edges |
| `Mod+F` | fullscreen |
| `Mod+Ctrl+F` | maximize in layout |
| `Mod+R` | cycle primary extent |
| `Mod+Equal` / `Mod+Ctrl+Minus` | grow primary / shrink secondary |
| `Mod+Comma` / `Mod+Period` | consume window left / right |
| `Mod+W` | tab the focused window with its column |
| `Mod+O` | overview |
| `Alt+Tab` / `Alt+Shift+Tab` | Noctalia window switcher |

## Workspaces

| Binding | Action |
| --- | --- |
| `Mod+1..9`, `Mod+0` | switch to workspace 1..10 |
| `Mod+WheelUp/Down` | previous / next workspace (150 ms cooldown) |
| `Mod+Shift+1..9` | move window to workspace, follow |
| `Ctrl+Alt+1..0` | move window to workspace, stay |
| `Ctrl+Alt+H/L`, `Ctrl+Alt+Left/Right` | previous / next workspace |

Scratchpad: `Mod+Space` toggle, `Mod+Shift+Space` send, `Mod+Ctrl+Space`
restore, `Mod+Tab` next.

## Media keys

Volume, mute, play/pause, next/previous, brightness are routed through
`noctalia msg` so the shell draws its OSDs. They stay active while locked.

## Global shortcuts registered by apps

WeChat registers its screenshot shortcut through the XDG portal; the bind is
approved once in `[global_shortcuts."wechat"]`. This only works when WeChat runs
on the Wayland QPA (see `bin/xwayland-app-toggle`).
