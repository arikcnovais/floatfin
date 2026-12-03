#!/usr/bin/bash
set -euo pipefail

# Surpa is a download (Paper completed with Surfn) with no package server to
# fetch it from, so the tarball travels in files/art and is unpacked here.
# It is non-commercial: CC-BY-NC-SA 4.0 for the Surfn parts and CC-BY-SA 4.0
# for Paper. Both licences travel with the artwork; see NOTICE beside it.
#
# A missing archive is a warning, not a failure: the desktop falls back to the
# Papirus package and then to Adwaita.
#
# Overridable for testing: SURPA_ARCHIVE, ICON_DIR.
ARCHIVE="${SURPA_ARCHIVE:-/tmp/files/art/surpa-26.11.04.tar.xz}"
ICON_DIR="${ICON_DIR:-/usr/share/icons}"

if [[ ! -s "$ARCHIVE" ]]; then
    printf 'warning: %s is missing; the icon fallback stays\n' "$ARCHIVE" >&2
    exit 0
fi

work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT
tar -xJf "$ARCHIVE" -C "$work"

if [[ ! -s "$work/Surpa/index.theme" ]]; then
    printf 'warning: %s has no Surpa/index.theme; the icon fallback stays\n' "$ARCHIVE" >&2
    exit 0
fi

install -d -m 755 "$ICON_DIR"
rm -rf "$ICON_DIR/Surpa"
cp -a "$work/Surpa" "$ICON_DIR/Surpa"

# Both licences require the credits to travel with the icons.
if [[ -d "$work/LICENSES" ]]; then
    install -d -m 755 "$ICON_DIR/Surpa/LICENSES"
    cp -a "$work/LICENSES/." "$ICON_DIR/Surpa/LICENSES/"
fi

# The cache makes the first login fast; a failure here is cosmetic.
gtk-update-icon-cache -f -t "$ICON_DIR/Surpa" >/dev/null 2>&1 || true
printf 'Surpa icons installed to %s/Surpa\n' "$ICON_DIR"
