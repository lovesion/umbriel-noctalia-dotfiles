#!/usr/bin/env bash
# Install these dotfiles into the current user's home.
#
#   ./install.sh            # install / overwrite, with a timestamped backup
#   ./install.sh --dry-run  # print what would happen
#   ./install.sh --force    # also overwrite while Noctalia is running (unsafe)
#
# @HOME@ placeholders in the source tree are replaced with $HOME on the way in,
# so the repository never needs to contain a real username or absolute path.
set -euo pipefail

ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
BACKUP="$HOME/.dotfiles-backup-$(date +%Y%m%d-%H%M%S)"
DRY_RUN=0
FORCE=0

for arg in "$@"; do
    case "$arg" in
        --dry-run) DRY_RUN=1 ;;
        --force) FORCE=1 ;;
        -h|--help)
            sed -n '2,9p' "${BASH_SOURCE[0]}" | sed 's/^# \{0,1\}//'
            exit 0
            ;;
        *)
            echo "unknown argument: $arg" >&2
            exit 2
            ;;
    esac
done

if pgrep -x noctalia >/dev/null 2>&1 && [[ $DRY_RUN -eq 0 && $FORCE -eq 0 ]]; then
    cat >&2 <<'EOF'
Noctalia is running. It keeps settings.toml in memory and will write it back,
overwriting what this script installs. Log out first, or stop the shell, then
run this again.
EOF
    exit 1
fi

say() { printf '%s\n' "$*"; }

install_file() {
    local src="$1" rel="$2" mode="$3"
    local dst="$HOME/$rel"

    if [[ $DRY_RUN -eq 1 ]]; then
        say "would install $rel"
        return
    fi

    if [[ -e "$dst" ]]; then
        mkdir -p "$BACKUP/$(dirname "$rel")"
        cp -a "$dst" "$BACKUP/$rel"
    fi

    mkdir -p "$(dirname "$dst")"
    sed "s|@HOME@|$HOME|g" "$ROOT/$src" > "$dst.tmp.$$"
    chmod "$mode" "$dst.tmp.$$"
    mv "$dst.tmp.$$" "$dst"
    say "installed $rel"
}

# Compositor
install_file config/umbriel/config.toml .config/umbriel/config.toml 644

# Outputs are machine-specific. Never clobber a real one; seed it if missing.
if [[ -e "$HOME/.config/umbriel/outputs.toml" ]]; then
    say "kept existing .config/umbriel/outputs.toml"
elif [[ $DRY_RUN -eq 1 ]]; then
    say "would seed .config/umbriel/outputs.toml from the example"
else
    install_file config/umbriel/outputs.toml.example .config/umbriel/outputs.toml 644
    say "note: edit .config/umbriel/outputs.toml — the example is for eDP-1"
fi

# Shell
install_file config/noctalia/config.toml .config/noctalia/config.toml 644
install_file config/noctalia/settings.toml .local/state/noctalia/settings.toml 644

# Menu styles used by winmenu (wofi)
install_file config/wofi/config .config/wofi/config 644
install_file config/wofi/winmenu.css .config/wofi/winmenu.css 644

# Helper scripts
for f in runmenu winmenu toggle-wechat toggle-qq xwayland-app-toggle; do
    install_file "bin/$f" ".local/bin/$f" 755
done

say ""
if [[ -n "$(ls -A "$BACKUP" 2>/dev/null || true)" ]]; then
    say "backup of replaced files: $BACKUP"
fi

if [[ $DRY_RUN -eq 0 ]] && command -v umbriel >/dev/null 2>&1; then
    say ""
    say "validating compositor config:"
    umbriel config validate || say "validation failed — fix config.toml before logging in"
fi

cat <<'EOF'

Next steps:
  1. Edit ~/.config/umbriel/outputs.toml (connector name, mode, scale).
  2. Check the @HOME@-free keybinds in ~/.config/umbriel/config.toml; remove
     the WeChat/QQ examples if you do not use those apps.
  3. Install the fonts/cursors you actually use; the repo ships no binaries.
  4. Log out and back in. Keep a TTY (Ctrl+Alt+F2) handy for the first login.
EOF
