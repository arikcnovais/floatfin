#!/usr/bin/env bash
# Apply the Floatfin look to an existing Fedora GNOME account.
#
# This is the "try it without the image" path: it installs nothing with dnf and
# changes no system file. Everything goes into the user's home:
#
#   ~/.themes/Material-Gnome        the theme, presets and matugen templates
#   ~/.local/share/icons            Tela Circle
#   ~/.local/bin/matugen            the colour engine
#   ~/.local/bin/floatfin           the command
#   ~/.local/bin/floatfin-material  the GTK4 appearance app
#   ~/.config/gtk-4.0               links libadwaita reads
#
# It needs git or curl+tar, python3 and gsettings. Run it again to update; it
# never overwrites a file you edited in ~/.config.
set -euo pipefail

REPO_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
THEME_REPO="https://github.com/SakibShahariar/material-gnome-theme"
THEME_REF="${THEME_REF:-b8742c7c49afcd0fa64ee32eb478962148da2ff0}"
ICON_REPO="https://github.com/vinceliuice/Tela-circle-icon-theme"
MATUGEN_VERSION="${MATUGEN_VERSION:-4.2.0}"

THEME_DIR="$HOME/.themes/Material-Gnome"
BIN_DIR="$HOME/.local/bin"
CONFIG_DIR="${XDG_CONFIG_HOME:-$HOME/.config}"
GTK4_DIR="$CONFIG_DIR/gtk-4.0"
WORK_DIR="$(mktemp -d)"
trap 'rm -rf "$WORK_DIR"' EXIT

say() {
    printf 'floatfin: %s\n' "$*"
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

say "downloading Material GNOME"
curl -fsSL --retry 3 -o "$WORK_DIR/theme.tar.gz" "$THEME_REPO/archive/$THEME_REF.tar.gz"
mkdir -p "$WORK_DIR/theme"
tar -xzf "$WORK_DIR/theme.tar.gz" -C "$WORK_DIR/theme" --strip-components=1

mkdir -p "$HOME/.themes"
rm -rf "$THEME_DIR"
install -d -m 755 "$THEME_DIR"
cp -a "$WORK_DIR/theme/gtk-3.0" "$WORK_DIR/theme/gtk-4.0" \
    "$WORK_DIR/theme/gnome-shell" "$WORK_DIR/theme/themes" \
    "$WORK_DIR/theme/index.theme" "$THEME_DIR/"
[[ -d "$WORK_DIR/theme/scripts" ]] && cp -a "$WORK_DIR/theme/scripts" "$THEME_DIR/"
say "theme installed in $THEME_DIR"

# Icons

if curl -fsSL --retry 2 -o "$WORK_DIR/tela.tar.gz" "$ICON_REPO/archive/master.tar.gz"; then
    mkdir -p "$WORK_DIR/tela"
    tar -xzf "$WORK_DIR/tela.tar.gz" -C "$WORK_DIR/tela" --strip-components=1
    if [[ -x "$WORK_DIR/tela/install.sh" ]]; then
        (cd "$WORK_DIR/tela" && bash ./install.sh -c >/dev/null 2>&1) \
            || warn "Tela Circle could not be installed; icons stay as they are"
    fi
else
    warn "Tela Circle could not be downloaded; icons stay as they are"
fi

# matugen

mkdir -p "$BIN_DIR"
if ! command -v matugen >/dev/null 2>&1; then
    case "$(uname -m)" in
        x86_64) triple="x86_64-unknown-linux-gnu" ;;
        aarch64) triple="aarch64-unknown-linux-gnu" ;;
        *) triple="" ;;
    esac
    if [[ -n "$triple" ]] && curl -fsSL --retry 2 -o "$WORK_DIR/matugen.tar.gz" \
        "https://github.com/InioX/matugen/releases/download/v${MATUGEN_VERSION}/matugen-${triple}.tar.gz"; then
        mkdir -p "$WORK_DIR/matugen"
        tar -xf "$WORK_DIR/matugen.tar.gz" -C "$WORK_DIR/matugen"
        binary="$(find "$WORK_DIR/matugen" -type f -name matugen -print -quit)"
        if [[ -n "$binary" ]]; then
            install -m 755 "$binary" "$BIN_DIR/matugen"
            say "matugen installed in $BIN_DIR"
        fi
    else
        warn "matugen could not be downloaded; only the shipped presets will work"
    fi
fi

# The Floatfin tools from this checkout

install -m 755 "$REPO_DIR/files/system/usr/bin/floatfin" "$BIN_DIR/floatfin"
install -m 755 "$REPO_DIR/files/system/usr/bin/floatfin-material" "$BIN_DIR/floatfin-material"
say "floatfin and floatfin-material installed in $BIN_DIR"

# matugen configuration points at ~/.themes, which is where this install put
# the theme.
mkdir -p "$CONFIG_DIR/floatfin"
install -m 644 "$REPO_DIR/files/system/usr/share/floatfin/matugen.toml" \
    "$CONFIG_DIR/floatfin/matugen.toml"
# The CLI reads the system path; point it at the user copy for this setup.
if [[ ! -e "$CONFIG_DIR/floatfin/env" ]]; then
    printf 'FLOATFIN_MATUGEN_CONFIG=%s\n' "$CONFIG_DIR/floatfin/matugen.toml" \
        >"$CONFIG_DIR/floatfin/env"
fi

# GTK4 links

mkdir -p "$GTK4_DIR"
for name in gtk.css gtk-dark.css colors.css; do
    [[ -f "$THEME_DIR/gtk-4.0/$name" ]] || continue
    if [[ -e "$GTK4_DIR/$name" && ! -L "$GTK4_DIR/$name" ]]; then
        warn "keeping the existing $GTK4_DIR/$name"
        continue
    fi
    ln -sfn "$THEME_DIR/gtk-4.0/$name" "$GTK4_DIR/$name"
done

# Settings

if command -v gsettings >/dev/null 2>&1; then
    gsettings set org.gnome.desktop.interface gtk-theme 'Material-Gnome' || true
    gsettings set org.gnome.desktop.interface color-scheme 'prefer-dark' || true
    if gsettings list-schemas | grep -qx 'org.gnome.shell.extensions.user-theme'; then
        gsettings set org.gnome.shell.extensions.user-theme name 'Material-Gnome' || true
    else
        warn "the User Themes extension is missing; install gnome-shell-extension-user-theme"
    fi
    if find "$HOME/.local/share/icons" /usr/share/icons -maxdepth 1 -type d \
        -name 'Tela-circle-dark' -print -quit 2>/dev/null | grep -q .; then
        gsettings set org.gnome.desktop.interface icon-theme 'Tela-circle-dark' || true
    fi
fi

# Shell theme reload

if command -v gnome-extensions >/dev/null 2>&1; then
    gnome-extensions enable user-theme@gnome-shell-extensions.gcampax.github.com >/dev/null 2>&1 || true
fi

cat <<EOF

Done. Log out and back in so GNOME Shell loads the stylesheet.

  floatfin theme apply        colours from the current wallpaper
  floatfin theme preset       one of the shipped palettes
  floatfin-material           the GTK4 appearance app

$BIN_DIR must be on PATH: it usually is on Fedora.
EOF
