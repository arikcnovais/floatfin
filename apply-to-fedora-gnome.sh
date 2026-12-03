#!/usr/bin/env bash
# Apply the Cerasus look to an existing Fedora GNOME account.
#
# This is the "try it without the image" path: it installs nothing with dnf and
# changes no system file. Everything goes into the user's home:
#
#   ~/.local/share/themes/Arc-*     the eight Arc colours, light and dark
#   ~/.local/share/icons/Surpa      the icon theme
#   ~/.local/bin/cherry             the command
#   ~/.local/bin/cherry-material  the GTK4 appearance app
#   ~/.config/gtk-4.0               links libadwaita reads
#
# It needs git or curl+tar, python3 and gsettings. Run it again to update; it
# never overwrites a file you edited in ~/.config.
set -euo pipefail

REPO_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
THEME_DIR="$HOME/.local/share/themes/Arc-Aqua-Dark"
BIN_DIR="$HOME/.local/bin"
CONFIG_DIR="${XDG_CONFIG_HOME:-$HOME/.config}"
GTK4_DIR="$CONFIG_DIR/gtk-4.0"
WORK_DIR="$(mktemp -d)"
trap 'rm -rf "$WORK_DIR"' EXIT

say() {
    printf 'cherry: %s\n' "$*"
}

warn() {
    printf 'warning: %s\n' "$*" >&2
}

need() {
    command -v "$1" >/dev/null 2>&1 || {
        printf 'error: %s is required\n' "$1" >&2
        exit 1
    }
}

need curl
need tar
need python3

# Theme

say "installing the Arc themes"
THEMES_DIR="$HOME/.local/share/themes" \
    WORK_DIR="$WORK_DIR/arc" \
    bash "$REPO_DIR/files/scripts/install-arc-themes.sh"

# Icons

if [[ -r "$REPO_DIR/files/art/surpa-26.11.04.tar.xz" ]]; then
    ICON_DIR="$HOME/.local/share/icons" \
        SURPA_ARCHIVE="$REPO_DIR/files/art/surpa-26.11.04.tar.xz" \
        bash "$REPO_DIR/files/scripts/install-surpa-icons.sh" \
        || warn "Surpa could not be unpacked; icons stay as they are"
else
    warn "files/art/surpa-26.11.04.tar.xz is missing; icons stay as they are"
fi

mkdir -p "$BIN_DIR"

# The Cerasus tools from this checkout

install -m 755 "$REPO_DIR/files/system/usr/bin/cherry" "$BIN_DIR/cherry"
install -m 755 "$REPO_DIR/files/system/usr/bin/cherry-material" "$BIN_DIR/cherry-material"
say "cherry and cherry-material installed in $BIN_DIR"

# The CLI looks in /usr/share/themes by default; this install put the themes in
# the user's own directory, so point it there.
mkdir -p "$CONFIG_DIR/cerasus"
if [[ ! -e "$CONFIG_DIR/cerasus/env" ]]; then
    printf 'CHERRY_THEMES_DIR=%s\n' "$HOME/.local/share/themes" \
        >"$CONFIG_DIR/cerasus/env"
fi

# GTK4 links

mkdir -p "$GTK4_DIR"
for name in gtk.css gtk-dark.css assets; do
    [[ -e "$THEME_DIR/gtk-4.0/$name" ]] || continue
    if [[ -e "$GTK4_DIR/$name" && ! -L "$GTK4_DIR/$name" ]]; then
        warn "keeping the existing $GTK4_DIR/$name"
        continue
    fi
    ln -sfn "$THEME_DIR/gtk-4.0/$name" "$GTK4_DIR/$name"
done

# Settings

if command -v gsettings >/dev/null 2>&1; then
    gsettings set org.gnome.desktop.interface gtk-theme 'Arc-Aqua-Dark' || true
    gsettings set org.gnome.desktop.interface color-scheme 'prefer-dark' || true
    if gsettings list-schemas | grep -qx 'org.gnome.shell.extensions.user-theme'; then
        gsettings set org.gnome.shell.extensions.user-theme name 'Arc-Aqua-Dark' || true
    else
        warn "the User Themes extension is missing; install gnome-shell-extension-user-theme"
    fi
    if find "$HOME/.local/share/icons" /usr/share/icons -maxdepth 1 -type d \
        -name 'Surpa' -print -quit 2>/dev/null | grep -q .; then
        gsettings set org.gnome.desktop.interface icon-theme 'Surpa' || true
    fi
fi

# Shell theme reload

if command -v gnome-extensions >/dev/null 2>&1; then
    gnome-extensions enable user-theme@gnome-shell-extensions.gcampax.github.com >/dev/null 2>&1 || true
fi

cat <<EOF

Done. Log out and back in so GNOME Shell loads the stylesheet.

  cherry theme color        the eight Arc colours; add one to apply it
  cherry theme mode light   Arc light and dark
  cherry-material           the GTK4 appearance app

$BIN_DIR must be on PATH: it usually is on Fedora.
EOF
