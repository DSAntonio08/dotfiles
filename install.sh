#!/bin/sh
# links this repo into ~/.config
#
#   ./install.sh              check deps, then link everything
#   ./install.sh --check      only check deps
#   ./install.sh --uninstall  remove the links and put back whatever was there before
#
# anything in the way gets moved to ~/.config/dotfiles-replaced/<date>/,
# nothing is deleted. running it twice is fine.
set -eu

DOT="$(cd "$(dirname "$0")" && pwd)"
CFG="${XDG_CONFIG_HOME:-$HOME/.config}"
BAK_ROOT="$CFG/dotfiles-replaced"
BAK="$BAK_ROOT/$(date +%Y%m%d-%H%M%S)"

# folders in this repo that get linked to ~/.config/<same name>
LINKS="niri quickshell ghostty"

missing=0

say()  { printf '%s\n' "$*"; }
ok()   { printf '  ok   %s\n' "$*"; }
nope() { printf '  !!   %s\n' "$*"; missing=$((missing + 1)); }

# need <command> <gentoo package> [note]
need() {
    if command -v "$1" >/dev/null 2>&1; then
        ok "$1"
    else
        nope "$1 missing (gentoo: $2)${3:+, $3}"
    fi
}

check_deps() {
    say "deps:"
    need niri     gui-wm/niri           "in guru"
    need qs       gui-apps/quickshell   "in guru"
    need ghostty  x11-terms/ghostty
    need wl-paste gui-apps/wl-clipboard
    need cliphist app-misc/cliphist     "in guru, only needed for Mod+X"

    if fc-list : family 2>/dev/null | grep -qi "jetbrains mono"; then
        ok "JetBrains Mono"
    else
        nope "JetBrains Mono missing (gentoo: media-fonts/jetbrains-mono)"
    fi

    if [ -f /etc/pam.d/swaylock ]; then
        ok "/etc/pam.d/swaylock"
    else
        nope "/etc/pam.d/swaylock missing, the lock screen logs in through it (gentoo: gui-apps/swaylock)"
    fi

    if ! command -v gentoo-pipewire-launcher >/dev/null 2>&1; then
        say "  --   no gentoo-pipewire-launcher. fine if you're not on gentoo + openrc,"
        say "       just delete that spawn-at-startup line in niri/config.kdl"
    fi
}

# link <name>: ~/.config/<name> -> this repo/<name>
link() {
    src="$DOT/$1"
    dst="$CFG/$1"
    if [ -L "$dst" ] && [ "$(readlink "$dst")" = "$src" ]; then
        ok "$dst already linked"
        return
    fi
    if [ -e "$dst" ] || [ -L "$dst" ]; then
        mkdir -p "$BAK"
        mv "$dst" "$BAK/"
        say "  moved  $dst -> $BAK/"
    fi
    ln -s "$src" "$dst"
    say "  linked $dst -> $src"
}

# remove_link <name>: undo link(), put the newest backup back if there is one
remove_link() {
    dst="$CFG/$1"
    if [ -L "$dst" ] && [ "$(readlink "$dst")" = "$DOT/$1" ]; then
        rm "$dst"
        say "  removed $dst"
        last="$(ls -1d "$BAK_ROOT"/*/"$1" 2>/dev/null | sort | tail -n 1)"
        if [ -n "$last" ]; then
            mv "$last" "$dst"
            say "  restored $dst from $last"
        fi
    else
        say "  skip   $dst (not linked to this repo)"
    fi
}

case "${1:-}" in
    "") ;;
    --check)
        check_deps
        exit 0
        ;;
    --uninstall)
        say "unlinking:"
        for name in $LINKS; do remove_link "$name"; done
        say ""
        say "done. log out and back in to get your old setup back."
        exit 0
        ;;
    -h|--help)
        sed -n '2,9p' "$0" | sed 's/^# \{0,1\}//'
        exit 0
        ;;
    *)
        say "no idea what '$1' is, try --help"
        exit 1
        ;;
esac

check_deps
if [ "$missing" -gt 0 ]; then
    say ""
    say "$missing thing(s) missing. linking anyway, those parts just won't work until they're installed."
fi

say ""
say "linking:"
mkdir -p "$CFG"
for name in $LINKS; do link "$name"; done

# gtk apps (nautilus, file pickers...) in light mode so they match
if command -v gsettings >/dev/null 2>&1; then
    gsettings set org.gnome.desktop.interface color-scheme prefer-light 2>/dev/null && ok "gtk apps set to light mode"
fi

say ""
say "done. first time? just log out and back into niri, that starts everything."
