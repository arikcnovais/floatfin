#!/usr/bin/bash
set -euo pipefail

# Conservative cleanup of Fedora background jobs that add no value on an
# immutable Sway desktop. Bluetooth, ModemManager, Avahi and printing stay:
# users expect them to work without a trip to the terminal.
#
# Everything is guarded so a renamed or removed unit cannot break a build.

disable_if_present() {
    if [[ -e "/usr/lib/systemd/system/$1" || -e "/etc/systemd/system/$1" ]]; then
        systemctl disable "$1" >/dev/null 2>&1 || true
    fi
}

mask_if_present() {
    if [[ -e "/usr/lib/systemd/system/$1" || -e "/etc/systemd/system/$1" ]]; then
        systemctl mask "$1" >/dev/null 2>&1 || true
    fi
}

# Crash reporting is not useful on an immutable image; logs belong in journald.
mask_if_present abrtd.service
mask_if_present abrt-journal-core.service
mask_if_present abrt-oops.service
mask_if_present abrt-xorg.service

# Network printer discovery is noisy and cups still works without it.
disable_if_present cups-browsed.service

# Package metadata refresh is handled by rpm-ostree, not dnf.
mask_if_present dnf-makecache.timer

# Red Hat subscription tooling is irrelevant on Fedora.
disable_if_present rhsmcertd.service

# Sway does not use switcheroo-control or tuned profiles.
disable_if_present switcheroo-control.service
disable_if_present tuned.service

# Legacy units from older Atomic bases, kept guarded in case a future base
# still ships them.
for unit in \
    ublue-update.timer \
    ublue-system-setup.service \
    ublue-user-setup.service \
    ublue-flatpak-manager.service \
    ublue-os-media-automount.service \
    uupd.timer; do
    disable_if_present "$unit"
done

# Remove the old UBlue MOTD helpers if they survived.
rm -f /etc/profile.d/ublue-motd.sh
rm -f /usr/bin/ublue-motd
rm -f /usr/bin/umotd

echo "Floatfin background-service cleanup complete."
