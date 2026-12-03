#!/usr/bin/bash
set -euo pipefail

# Arc, recoloured.
#
# Erik Dubois publishes the kiro-arc recolours as Arch packages in his nemesis
# repository rather than as a source tree, so the pinned set is fetched and
# unpacked into /usr/share/themes. The packages carry GTK3, GTK4 and the
# window-manager artwork but no GNOME Shell stylesheet, so Arc's own is added
# here with its blue accent remapped to the colour of the theme.
#
# A failed download is a warning: the desktop falls back to the Papirus package
# and then to Adwaita instead of losing the build.
#
# Overridable for testing: ARC_SHA, ARC_BASE, ARC_VERSION, THEMES_DIR,
# WORK_DIR, COLOURS.
ARC_SHA="${ARC_SHA:-bee12aaa529b1d364af83094a143e9c19788dd6f}"
ARC_BASE="${ARC_BASE:-https://raw.githubusercontent.com/erikdubois/nemesis_repo/${ARC_SHA}/x86_64}"
ARC_VERSION="${ARC_VERSION:-26.10-01}"
THEMES_DIR="${THEMES_DIR:-/usr/share/themes}"
WORK_DIR="${WORK_DIR:-$(mktemp -d)}"
COLOURS="${COLOURS:-aqua blue-sky emerald tangerine crimson pink purpley casablanca}"

cleanup() {
    [[ -n "${KEEP_WORK_DIR:-}" ]] || rm -rf "$WORK_DIR"
}
trap cleanup EXIT

warn() {
    printf 'warning: %s\n' "$*" >&2
}

# fetch <url> <destination>: retried, never fatal.
fetch() {
    local url="$1" destination="$2"

    if curl -fsSL --retry 3 -o "$destination" "$url" \
        && [[ -s "$destination" ]]; then
        return 0
    fi
    warn "could not download $url"
    rm -f "$destination"
    return 1
}

# The accent each package was compiled with, read out of its gresource. Kept
# here so the shell stylesheet can be generated without binutils.
accent_for() {
    case "$1" in
        aqua) printf '#66a8cb' ;;
        blue-sky) printf '#7684a8' ;;
        emerald) printf '#1fa732' ;;
        tangerine) printf '#ff9500' ;;
        crimson) printf '#dc143c' ;;
        pink) printf '#ce6ca2' ;;
        purpley) printf '#8d2dc9' ;;
        casablanca) printf '#fdb95b' ;;
        *) printf '' ;;
    esac
}

# The shell stylesheet source. Arc ships it only with the dark variant, which is
# what GNOME Shell looks like anyway, so every Cerasus colour starts from it.
shell_source=""
if fetch "$ARC_BASE/arc-gtk-theme-20221218-2-any.pkg.tar.zst" "$WORK_DIR/arc.pkg.tar.zst"; then
    mkdir -p "$WORK_DIR/arc"
    if tar --zstd -xf "$WORK_DIR/arc.pkg.tar.zst" -C "$WORK_DIR/arc" \
        usr/share/themes/Arc-Dark/gnome-shell; then
        shell_source="$WORK_DIR/arc/usr/share/themes/Arc-Dark/gnome-shell"
    fi
fi
if [[ -z "$shell_source" ]]; then
    warn "Arc's shell stylesheet is unavailable; the shell keeps its own look"
fi

install -d -m 755 "$THEMES_DIR"
installed=0
for colour in $COLOURS; do
    package="kiro-arc-${colour}-${ARC_VERSION}-any.pkg.tar.zst"
    if ! fetch "$ARC_BASE/$package" "$WORK_DIR/$colour.pkg.tar.zst"; then
        continue
    fi
    mkdir -p "$WORK_DIR/$colour"
    tar --zstd -xf "$WORK_DIR/$colour.pkg.tar.zst" -C "$WORK_DIR/$colour"
    if [[ ! -d "$WORK_DIR/$colour/usr/share/themes" ]]; then
        warn "$package has no themes directory"
        continue
    fi
    cp -a "$WORK_DIR/$colour/usr/share/themes/." "$THEMES_DIR/"
    installed=$((installed + 1))
done

if (( installed == 0 )); then
    warn "no Arc colour could be installed; the icon and GTK fallbacks stay"
    exit 0
fi

if [[ -n "$shell_source" ]]; then
    for dir in "$THEMES_DIR"/Arc-*; do
        [[ -d "$dir" ]] || continue
        name="$(basename "$dir")"
        colour="${name#Arc-}"
        colour="${colour%-Darker}"
        colour="${colour%-Lighter}"
        colour="${colour%-Dark}"
        accent="$(accent_for "$(printf '%s' "$colour" | tr '[:upper:]' '[:lower:]')")"
        [[ -n "$accent" ]] || continue

        install -d -m 755 "$dir/gnome-shell"
        install -m 644 "$shell_source/gnome-shell.css" "$dir/gnome-shell/gnome-shell.css"
        for assets in common-assets dark-assets; do
            [[ -d "$shell_source/$assets" ]] || continue
            cp -a "$shell_source/$assets" "$dir/gnome-shell/"
        done

        # The accent family in Arc's stylesheet is blue at hue 200-225 with high
        # saturation; every shade of it moves to the target hue and keeps its
        # own lightness, so menus, the dash and the focus rings all match the
        # GTK theme without flattening Arc's shading.
        python3 - "$dir/gnome-shell/gnome-shell.css" "$accent" <<'PY'
import colorsys
import pathlib
import re
import sys

path, accent = sys.argv[1], sys.argv[2]
target = tuple(int(accent.lstrip("#")[i:i + 2], 16) / 255 for i in (0, 2, 4))
target_hue = colorsys.rgb_to_hls(*target)[0]


def remap(match):
    value = match.group(0)
    red, green, blue = (int(value[i:i + 2], 16) / 255 for i in (1, 3, 5))
    hue, light, saturation = colorsys.rgb_to_hls(red, green, blue)
    if 200 <= hue * 360 <= 225 and saturation >= 0.5 and 0.35 <= light <= 0.95:
        moved = colorsys.hls_to_rgb(target_hue, light, saturation)
        return "#%02x%02x%02x" % tuple(round(channel * 255) for channel in moved)
    return value


file = pathlib.Path(path)
file.write_text(re.sub(r"#[0-9a-fA-F]{6}\b", remap, file.read_text()))
PY
    done
fi

printf 'Arc themes installed to %s (%d colour(s))\n' "$THEMES_DIR" "$installed"
