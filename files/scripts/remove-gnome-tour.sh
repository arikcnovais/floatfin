#!/usr/bin/bash
# Remove GNOME's own welcome Tour.
#
# Floatblue Setup is the welcome wizard, and it already opens once at the first
# login. GNOME's Tour would race it for the same screen and only explains a
# stock desktop that this image does not ship, so it goes away with its desktop
# entry and its autostart entry.
#
# This is a script rather than a line in the dnf module's remove list because
# `dnf remove` fails on a package that is not installed, and whether Silverblue
# carries gnome-tour has changed between releases. Here a missing package is
# simply nothing to do.
set -euo pipefail

if command -v rpm >/dev/null 2>&1 && rpm -q gnome-tour >/dev/null 2>&1; then
    printf 'Removing GNOME Tour:\n'
    dnf -y remove gnome-tour
fi

# Leftovers, in case a future release renames the package but keeps the entry.
for leftover in \
    /usr/share/applications/org.gnome.Tour.desktop \
    /etc/xdg/autostart/org.gnome.Tour.desktop; do
    if [[ -e "$leftover" ]]; then
        printf 'Removing %s\n' "$leftover"
        rm -f "$leftover"
    fi
done
