#!/usr/bin/bash
set -euo pipefail

# Generates a GNOME wallpaper XML that registers every image and dynamic
# wallpaper in a directory with GNOME's wallpaper picker
# (Settings -> Wallpaper).
#
# GNOME only offers wallpapers that are listed in /usr/share/gnome-background-
# properties/*.xml; bare image files dumped into /usr/share/backgrounds are
# ignored. Collections that are copied in flat (Ubuntu, KDE, System76,
# Framework...) therefore need one of these files generated per directory.
#
# A dynamic (time-of-day) wallpaper is a slideshow XML file. When one is found
# in the wallpaper directory it is registered as a single entry, which GNOME
# marks with a timer icon in the picker.
#
# Budgie's background handler does not understand the slideshow XML format: it
# sets the XML file itself as the picture and renders nothing. Set
# FLOATFIN_WALLPAPERS_STATIC_ONLY=1 to register only images, which is what the
# Budgie recipe does.
#
# Usage:
#   generate-gnome-wallpaper-xml.sh <wallpaper-dir> <xml-name> [display-prefix]
#   [output-dir]
#
#   wallpaper-dir  directory to scan for images and slideshow XMLs (recursive)
#   xml-name       base name of the generated file, e.g. "kde-wallpapers"
#   display-prefix short label shown in front of each entry, e.g. "KDE"
#   output-dir     where to write the .xml (default: /usr/share/gnome-background-properties)

wallpaper_dir="${1:?usage: $0 <wallpaper-dir> <xml-name> [display-prefix] [output-dir]}"
xml_name="${2:?usage: $0 <wallpaper-dir> <xml-name> [display-prefix] [output-dir]}"
display_prefix="${3:-}"
output_dir="${4:-/usr/share/gnome-background-properties}"

wallpaper_globs=(
    -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.png' -o
    -iname '*.svg' -o -iname '*.webp' -o -iname '*.jxl' -o
    -iname '*.avif' -o -iname '*.gif'
)
if [[ "${FLOATFIN_WALLPAPERS_STATIC_ONLY:-0}" != "1" ]]; then
    wallpaper_globs+=( -o -iname '*.xml' )
fi

if [[ ! -d "$wallpaper_dir" ]]; then
    echo "error: wallpaper directory does not exist: $wallpaper_dir" >&2
    exit 1
fi

mkdir -p "$output_dir"
out="$output_dir/$xml_name.xml"

xml_escape() {
    sed -e 's/&/\&amp;/g' -e 's/</\&lt;/g' -e 's/>/\&gt;/g' -e 's/"/\&quot;/g'
}

{
    printf '%s\n' '<?xml version="1.0" encoding="UTF-8"?>'
    # No DOCTYPE: the images we register ship without the gnome-backgrounds
    # DTD (install-floatfin-wallpapers.sh purges /usr/share/backgrounds/gnome),
    # and GNOME parses this list with GMarkup, which does not resolve DTDs.
    # Referencing the missing file would only leave a dangling path behind.
    printf '%s\n' '<wallpapers>'
    while IFS= read -r -d '' image; do
        name="${image##*/}"
        name="${name%.*}"
        name="${name//_/ }"
        name="${name//-/ }"
        if [[ "${image,,}" == *.xml ]]; then
            # A dynamic wallpaper is a slideshow XML. Register the XML itself,
            # not the images it references, so Settings shows one timer entry.
            if ! grep -q '<background' "$image"; then
                continue
            fi
            name="$name (dynamic)"
        fi
        if [[ -n "$display_prefix" ]]; then
            name="$display_prefix: $name"
        fi
        name="$(printf '%s' "$name" | xml_escape)"
        image="$(printf '%s' "$image" | xml_escape)"
        printf '  <wallpaper deleted="false">\n'
        printf '    <name>%s</name>\n' "$name"
        printf '    <filename>%s</filename>\n' "$image"
        printf '    <options>zoom</options>\n'
        printf '    <pcolor>#241f31</pcolor>\n'
        printf '    <scolor>#1c222f</scolor>\n'
        printf '  </wallpaper>\n'
    done < <(
        find "$wallpaper_dir" -type f \( "${wallpaper_globs[@]}" \) \
            -print0 | sort -z
    )
    printf '%s\n' '</wallpapers>'
} > "$out"

echo "Registered $(grep -c '<filename>' "$out") wallpapers from $wallpaper_dir in $out"