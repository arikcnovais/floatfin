#!/usr/bin/bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Purge every stock / distro background so the only wallpapers available are
# the floatfin collection. gnome-backgrounds itself cannot be removed
# (gnome-shell depends on it), so we remove the files it ships instead and
# wipe the old registrations from the picker.

# KDE / Plasma collections (kde-wallpapers, plasma-workspace-wallpapers).
rm -rf /usr/share/wallpapers

# Everything under /usr/share/backgrounds except our floatfin set: the stock
# GNOME backgrounds, Fedora release wallpapers, and any collection that a
# previous/external build dropped in.
find /usr/share/backgrounds -mindepth 1 -maxdepth 1 ! -name floatfin -exec rm -rf {} +

# Drop the pre-existing wallpaper registrations (gnome-backgrounds-extras,
# Fedora release XMLs, GDM fallbacks, ...).
rm -f /usr/share/gnome-background-properties/*.xml

# Budgie's background handler sets slideshow XMLs as a plain picture and
# renders nothing (only GNOME parses the time-of-day format). On a Budgie base
# register the static images only, so the picker never offers a wallpaper that
# turns the desktop black. `float sky` does the same at runtime.
static_only=0
if rpm -q budgie-desktop >/dev/null 2>&1 \
    || [ -x /usr/bin/budgie-desktop ] \
    || [ -d /usr/share/budgie-desktop ]; then
    static_only=1
fi

# Register the floatfin collection with the desktop's wallpaper picker
# (GNOME Settings -> Wallpaper, Budgie Control Center -> Background). The XML
# is generated from whatever images are in the directory, so new wallpapers
# only need to be dropped into files/system/usr/share/backgrounds/floatfin to
# show up in the picker.
wallpaper_xml=/usr/share/gnome-background-properties/floatfin.xml
FLOATFIN_WALLPAPERS_STATIC_ONLY="$static_only" \
    "$SCRIPT_DIR/generate-gnome-wallpaper-xml.sh" \
    /usr/share/backgrounds/floatfin floatfin "Floatfin"

# Fail the build if any shipped image or dynamic wallpaper did not make it into
# the picker: a registration that silently misses files is worse than a failed
# build.
shipped_images=$(find /usr/share/backgrounds/floatfin -type f \( \
    -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.png' -o \
    -iname '*.svg' -o -iname '*.webp' -o -iname '*.jxl' -o \
    -iname '*.avif' -o -iname '*.gif' \) | wc -l)
shipped_dynamic=$(find /usr/share/backgrounds/floatfin -type f -iname '*.xml' | wc -l)
if [[ "$static_only" -eq 1 ]]; then
    shipped_dynamic=0
fi
shipped=$((shipped_images + shipped_dynamic))
registered=$(grep -c '<wallpaper ' "$wallpaper_xml" || true)
if [[ "$shipped" -ne "$registered" ]]; then
    echo "error: $shipped wallpapers shipped but only $registered registered in $wallpaper_xml" >&2
    exit 1
fi

if [[ "$static_only" -eq 1 ]]; then
    echo "Purged stock wallpapers; $registered static floatfin wallpapers registered (Budgie cannot render dynamic XML)."
else
    echo "Purged stock wallpapers; $registered floatfin wallpapers registered in the picker."
fi
