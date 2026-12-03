#!/usr/bin/env bash
# The Floatblue look on any GNOME desktop, without root.
#
# It installs nothing with a package manager and writes no system file:
# everything lands in the user's home, so it works the same on Fedora, Ubuntu,
# Arch, openSUSE or anything else running GNOME 45 or newer.
#
#   ~/.local/share/themes/Flat-Remix-GTK-*   eight colours, light and dark
#   ~/.local/share/themes/Flat-Remix-*       the GNOME Shell sheets
#   ~/.local/share/icons/Flat-Remix-*        the icon themes
#   ~/.local/bin/floatblue                   the command
#   ~/.local/bin/floatblue-material          the GTK4 appearance app
#   ~/.local/libexec/floatblue/theme-setup   the per-user defaults
#   ~/.config/gtk-4.0                        links libadwaita reads
#
# Run it again to update. It never overwrites a file you edited in ~/.config.
set -euo pipefail

REPO_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
THEME_NAME="Flat-Remix-GTK-Blue-Dark"
BIN_DIR="$HOME/.local/bin"
LIBEXEC_DIR="$HOME/.local/libexec/floatblue"
DATA_DIR="$HOME/.local/share"
CONFIG_DIR="${XDG_CONFIG_HOME:-$HOME/.config}"
GTK4_DIR="$CONFIG_DIR/gtk-4.0"
WORK_DIR="$(mktemp -d)"
trap 'rm -rf "$WORK_DIR"' EXIT

say() {
    printf 'floatblue: %s\n' "$*"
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

# GNOME is the target; another desktop still gets the files, but the settings
# below would land somewhere nothing reads them.
if [[ "${XDG_CURRENT_DESKTOP:-}${DESKTOP_SESSION:-}" != *GNOME* && "${XDG_CURRENT_DESKTOP:-}" != *gnome* ]]; then
    warn "this does not look like a GNOME session; the files are installed, the settings may not apply"
fi

need curl
need tar
need python3

# Theme and icons

say "installing Flat Remix into $DATA_DIR"
THEMES_DIR="$DATA_DIR/themes" \
    ICONS_DIR="$DATA_DIR/icons" \
    WORK_DIR="$WORK_DIR/themes" \
    bash "$REPO_DIR/files/scripts/install-flat-remix-themes.sh"

if [[ ! -d "$DATA_DIR/themes/$THEME_NAME" ]]; then
    printf 'error: %s did not install; the download failed\n' "$THEME_NAME" >&2
    exit 1
fi

# The tools

mkdir -p "$BIN_DIR" "$LIBEXEC_DIR" "$DATA_DIR/applications"

for tool in floatblue floatblue-material; do
    install -m 755 "$REPO_DIR/files/system/usr/bin/$tool" "$BIN_DIR/$tool"
done
install -m 755 "$REPO_DIR/files/system/usr/libexec/floatblue/theme-setup" \
    "$LIBEXEC_DIR/theme-setup"

# The apps' desktop entries and icons, so they show up in the app grid with
# their own icon instead of a generic placeholder.
for entry in "$REPO_DIR"/files/system/usr/share/applications/io.github.floatblue.*.desktop; do
    [[ -f "$entry" ]] || continue
    install -m 644 "$entry" "$DATA_DIR/applications/"
done
for size in 48 64 128 256; do
    source_dir="$REPO_DIR/files/system/usr/share/icons/hicolor/${size}x${size}/apps"
    [[ -d "$source_dir" ]] || continue
    mkdir -p "$DATA_DIR/icons/hicolor/${size}x${size}/apps"
    for icon in "$source_dir"/io.github.floatblue.*.png; do
        [[ -f "$icon" ]] || continue
        install -m 644 "$icon" "$DATA_DIR/icons/hicolor/${size}x${size}/apps/"
    done
done

# The CLI looks in /usr/share/themes by default; this install put the themes in
# the user's own directory, so point it there.
mkdir -p "$CONFIG_DIR/floatblue"
if [[ ! -e "$CONFIG_DIR/floatblue/env" ]]; then
    printf 'FLOATBLUE_THEMES_DIR=%s\n' "$DATA_DIR/themes" >"$CONFIG_DIR/floatblue/env"
fi

# GTK4 and libadwaita
#
# Flat Remix keeps the sheet libadwaita apps read in libadwaita/gtk.css, with
# the assets beside it. The plain gtk-4.0/ sheet is only the fallback.

mkdir -p "$GTK4_DIR"
for name in gtk.css gtk-dark.css; do
    source=""
    for candidate in "$DATA_DIR/themes/$THEME_NAME/libadwaita/$name" \
        "$DATA_DIR/themes/$THEME_NAME/gtk-4.0/$name"; do
        [[ -f "$candidate" ]] && source="$candidate" && break
    done
    [[ -n "$source" ]] || continue
    if [[ -e "$GTK4_DIR/$name" && ! -L "$GTK4_DIR/$name" ]]; then
        warn "keeping the existing $GTK4_DIR/$name"
        continue
    fi
    ln -sfn "$source" "$GTK4_DIR/$name"
done
for assets in "$DATA_DIR/themes/$THEME_NAME/libadwaita/assets" \
    "$DATA_DIR/themes/$THEME_NAME/gtk-4.0/assets"; do
    [[ -d "$assets" ]] || continue
    if [[ ! -e "$GTK4_DIR/assets" || -L "$GTK4_DIR/assets" ]]; then
        ln -sfn "$assets" "$GTK4_DIR/assets"
    fi
    break
done

# Settings

if command -v gsettings >/dev/null 2>&1; then
    gsettings set org.gnome.desktop.interface gtk-theme "$THEME_NAME" || true
    gsettings set org.gnome.desktop.interface color-scheme 'prefer-dark' || true
    if find "$DATA_DIR/icons" -maxdepth 1 -type d -name 'Flat-Remix-*' -print -quit | grep -q .; then
        gsettings set org.gnome.desktop.interface icon-theme 'Flat-Remix-Blue-Dark' || true
    fi
    if gsettings list-schemas | grep -qx 'org.gnome.shell.extensions.user-theme'; then
        gsettings set org.gnome.shell.extensions.user-theme name 'Flat-Remix-Dark' || true
    else
        warn "the User Themes extension is missing, so the shell keeps its own stylesheet"
    fi
fi

# The helper finishes what dconf cannot: it links the shell theme, turns the
# extensions on and records that it ran.
FLOATBLUE_THEMES_DIR="$DATA_DIR/themes" "$LIBEXEC_DIR/theme-setup" --force || \
    warn "theme-setup reported a problem; the GTK theme is still installed"

# What this host may still be missing for the GTK4 apps and the sandbox links.

case "$(uname -s)" in
Linux)
    if [[ -r /etc/os-release ]]; then
        # shellcheck disable=SC1091
        . /etc/os-release
        case "${ID:-}${ID_LIKE:-}" in
        *fedora* | *rhel*)
            note="sudo dnf install gtk4 libadwaita python3-gobject python3-pillow"
            ;;
        *debian* | *ubuntu*)
            note="sudo apt install libgtk-4-1 libadwaita-1-0 python3-gi python3-pil"
            ;;
        *arch*)
            note="sudo pacman -S gtk4 libadwaita python-gobject python-pillow"
            ;;
        *suse*)
            note="sudo zypper install gtk4 libadwaita1-gtk-4.0 typelib-1_0-Adw-1 python3-gobject"
            ;;
        *)
            note="install GTK 4, libadwaita and PyGObject from your distribution"
            ;;
        esac
        printf 'note: for floatblue-material, %s\n' "$note"
    fi
    ;;
esac

cat <<EOF

Done. Log out and back in so GNOME Shell loads the stylesheet.

  floatblue theme color        the eight Flat Remix colours; add one to apply it
  floatblue theme mode light   Flat Remix light and dark
  floatblue-material           the GTK4 appearance app

$BIN_DIR must be on PATH.
EOF
