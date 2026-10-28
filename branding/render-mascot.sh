#!/usr/bin/env bash
# Regenerate the fastfetch login mascot from branding/floatfin.png.
#
# Usage:
#   ./branding/render-mascot.sh
#
# The mascot is chafa "symbols" art: block glyphs in truecolor on the terminal
# background, 48 columns wide, which is what the login greeting in
# /usr/share/fish/vendor_conf.d/fish_greeting.fish renders next to the
# fastfetch module column. The transparent margin is trimmed first so the
# animal fills the 48x24 cell box instead of floating in it.
#
# Requires ImageMagick (magick) and chafa. The generated file is committed, so
# this only needs to run when branding/floatfin.png or the size/style changes.

set -euo pipefail

script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
repo_root="$(cd "$script_dir/.." && pwd)"

src="$repo_root/branding/floatfin.png"
out="$repo_root/files/system/usr/share/ublue-os/fastfetch/otter.txt"

# Cell box: 48 columns x 24 rows. Keeps the art ~square (a cell is about twice
# as tall as it is wide) while staying compact next to the fastfetch output.
size="48x24"

for tool in magick chafa; do
    if ! command -v "$tool" >/dev/null 2>&1; then
        echo "error: $tool is required to render the mascot" >&2
        exit 1
    fi
done

if [[ ! -f "$src" ]]; then
    echo "error: source image not found: $src" >&2
    exit 1
fi

tmp_dir="$(mktemp -d)"
trap 'rm -rf "$tmp_dir"' EXIT

magick "$src" -trim +repage "$tmp_dir/mascot.png"
chafa -f symbols -c full --symbols=block --size="$size" "$tmp_dir/mascot.png" > "$out"

echo "Wrote $(wc -l < "$out") lines of mascot art to ${out#"$repo_root"/}"
