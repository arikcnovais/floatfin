#!/usr/bin/bash
set -euo pipefail

# Flat Remix, for GTK, GNOME Shell and icons.
#
# The three upstream repositories are pinned by commit and fetched as archives
# at build time, so the image does not depend on a distribution package for its
# look. Eight colours ship, each with a light and a dark GTK sheet; the GNOME
# Shell sheet is Flat Remix's own Flat-Remix-Dark/Light (it has no colour of its
# own by design), and the icon theme follows light and dark.
#
# All three archives already contain the built themes: flat-remix-gtk commits
# its themes/ tree (GTK2, GTK3, GTK4 and libadwaita) alongside the sources, and
# flat-remix-gnome and flat-remix ship their sheets and icon sets ready to copy.
# Nothing here compiles SCSS or draws assets, so the build needs sassc,
# inkscape, optipng and make no more than it needs a browser. GNOME-Look and
# Pling are not used: their download links carry a per-upload id and sit behind
# a bot challenge, so they cannot be pinned or fetched unattended. The commit
# SHA is the pin, and codeload serves it.
#
# A failed download is a warning: the desktop falls back to Papirus and then to
# Adwaita instead of losing the build.
#
# Overridable for testing: GTK_SHA, GNOME_SHA, ICONS_SHA, THEMES_DIR, ICONS_DIR,
# WORK_DIR, COLOURS.
GTK_SHA="${GTK_SHA:-919494f4f4ede88e2efb45cd48b98db7cc23f6ee}"
GNOME_SHA="${GNOME_SHA:-b43c544b54ede3b663cb4bd8062b8da87b0203bb}"
ICONS_SHA="${ICONS_SHA:-d9d882860c3284c255898eabf7ba6135960ad38a}"
THEMES_DIR="${THEMES_DIR:-/usr/share/themes}"
ICONS_DIR="${ICONS_DIR:-/usr/share/icons}"
WORK_DIR="${WORK_DIR:-$(mktemp -d)}"
COLOURS="${COLOURS:-blue cyan green orange red teal violet yellow}"

cleanup() {
    [[ -n "${KEEP_WORK_DIR:-}" ]] || rm -rf "$WORK_DIR"
}
trap cleanup EXIT

warn() {
    printf 'warning: %s\n' "$*" >&2
}

# fetch <repository> <commit> <destination>: retried, never fatal.
fetch() {
    local repository="$1" commit="$2" destination="$3"
    local url="https://codeload.github.com/daniruiz/${repository}/tar.gz/${commit}"

    if curl -fsSL --retry 3 --retry-delay 2 -o "$destination" "$url" \
        && [[ -s "$destination" ]]; then
        return 0
    fi
    warn "could not download $repository at $commit"
    rm -f "$destination"
    return 1
}

# capitalise <blue> -> Blue; every Flat Remix directory uses these titles.
capitalise() {
    local value="$1"
    printf '%s%s\n' "$(printf '%s' "${value:0:1}" | tr '[:lower:]' '[:upper:]')" "${value:1}"
}

install -d -m 755 "$THEMES_DIR" "$ICONS_DIR"

# GTK: the eight colours, dark and light each, taken from the repository's own
# themes/ tree. gtk-dark.css is a symlink inside the theme and cp -a keeps it.
gtk_installed=0
if fetch flat-remix-gtk "$GTK_SHA" "$WORK_DIR/gtk.tar.gz"; then
    mkdir -p "$WORK_DIR/gtk"
    if tar -xzf "$WORK_DIR/gtk.tar.gz" -C "$WORK_DIR/gtk" --strip-components=1; then
        for colour in $COLOURS; do
            for mode in Light Dark; do
                name="Flat-Remix-GTK-$(capitalise "$colour")-$mode"
                source="$WORK_DIR/gtk/themes/$name"
                [[ -d "$source" ]] || continue
                rm -rf "${THEMES_DIR:?}/$name"
                cp -a "$source" "$THEMES_DIR/$name"
                gtk_installed=$((gtk_installed + 1))
            done
        done
    else
        warn "the Flat Remix GTK archive could not be unpacked"
    fi
fi

# GNOME Shell: Flat Remix's own sheets, ready to copy. They are named after the
# variant, not the accent, because upstream keeps the panel neutral on purpose.
if fetch flat-remix-gnome "$GNOME_SHA" "$WORK_DIR/gnome.tar.gz"; then
    mkdir -p "$WORK_DIR/gnome"
    if tar -xzf "$WORK_DIR/gnome.tar.gz" -C "$WORK_DIR/gnome" --strip-components=1; then
        for name in Flat-Remix-Dark Flat-Remix-Light; do
            source="$WORK_DIR/gnome/themes/$name"
            [[ -d "$source" ]] || { warn "the $name shell theme is missing from the archive"; continue; }
            rm -rf "${THEMES_DIR:?}/$name"
            cp -a "$source" "$THEMES_DIR/$name"
        done
    else
        warn "the Flat Remix GNOME archive could not be unpacked"
    fi
fi

# Icons: one colour in both modes. Every icon set is a full copy of the theme
# (about 15 MB each), so the image ships the blue set and lets the GTK accent
# be the thing that changes.
if fetch flat-remix "$ICONS_SHA" "$WORK_DIR/icons.tar.gz"; then
    mkdir -p "$WORK_DIR/icons"
    if tar -xzf "$WORK_DIR/icons.tar.gz" -C "$WORK_DIR/icons" --strip-components=1; then
        for name in Flat-Remix-Blue-Dark Flat-Remix-Blue-Light; do
            [[ -d "$WORK_DIR/icons/$name" ]] || { warn "the $name icon set is missing from the archive"; continue; }
            rm -rf "${ICONS_DIR:?}/$name"
            cp -a "$WORK_DIR/icons/$name" "$ICONS_DIR/$name"
        done
    else
        warn "the Flat Remix icon archive could not be unpacked"
    fi
fi

if (( gtk_installed == 0 )); then
    warn "no Flat Remix colour could be installed; Papirus and Adwaita stay"
    exit 0
fi

printf 'Flat Remix installed: %d GTK theme(s) in %s\n' "$gtk_installed" "$THEMES_DIR"
