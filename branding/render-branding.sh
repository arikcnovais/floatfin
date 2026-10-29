#!/usr/bin/env bash
# Regenerate the static Floatfin branding from branding/fox.png.
#
# Usage:
#   ./branding/render-branding.sh
#
# This rewrites the GDM/pixmap logos, the Plymouth watermark and the website
# icon. Each target keeps its original canvas size; the trimmed fox is scaled
# to fit and centred, so transparent margins stay balanced.
#
# Requires ImageMagick (magick). The generated files are committed, so this
# only needs to run when branding/fox.png changes.

set -euo pipefail

script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
repo_root="$(cd "$script_dir/.." && pwd)"

src="$repo_root/branding/fox.png"

if ! command -v magick >/dev/null 2>&1; then
    echo "error: magick is required to render the branding" >&2
    exit 1
fi

if [[ ! -f "$src" ]]; then
    echo "error: source image not found: $src" >&2
    exit 1
fi

tmp_dir="$(mktemp -d)"
trap 'rm -rf "$tmp_dir"' EXIT

# Crop the transparent margin once so every target is sized from the artwork.
magick "$src" -trim +repage "$tmp_dir/fox.png"

render() {
    local out="$1" size="$2"
    magick "$tmp_dir/fox.png" \
        -filter Lanczos \
        -resize "$size" \
        -background none \
        -gravity center \
        -extent "$size" \
        -strip \
        "$repo_root/$out"
    echo "Wrote $out ($size)"
}

# GDM and About/logo pixmaps (filenames are what the Fedora/Bluefin stack reads).
render files/system/usr/share/pixmaps/fedora-logo-icon.png 512x512
render files/system/usr/share/pixmaps/fedora-logo.png 500x204
render files/system/usr/share/pixmaps/fedora_logo_med.png 300x125
render files/system/usr/share/pixmaps/fedora_whitelogo_med.png 300x125
render files/system/usr/share/pixmaps/fedora-gdm-logo.png 175x85
render files/system/usr/share/pixmaps/fedora-logo-small.png 150x61

# Plymouth boot watermark (both names are used by the spinner theme).
render files/system/usr/share/plymouth/themes/spinner/watermark.png 298x86
render files/system/usr/share/plymouth/themes/spinner/silverblue-watermark.png 298x86

# Website header/hero icon.
render website/assets/img/fox.png 512x512
