#!/usr/bin/bash
# Floatfin Budgie optimization: the same lean-system pass as the GNOME
# editions, adapted so it cannot remove Budgie's own desktop or its app store.
#
#  1. Removes unused GNOME games, help docs and media/VM extras. Every package
#     is checked against the rpmdb first, so this is a no-op on the packages
#     Budgie Atomic does not ship. Discover is left alone; gnome-software is
#     only removed when Discover is present as the real store.
#  2. Disables the same background services/timers the GNOME editions trim
#     (Bluetooth, ModemManager, ABRT, printer browsing, tuned, reporting
#     daemons). Units that do not exist are skipped.
#  3. Keeps Fedora's automatic update timer: Budgie Atomic has no uupd.timer,
#     so disabling it here would leave the image without automatic updates.
#  4. Masks PackageKit and the user-level Tracker/LocalSearch indexers when the
#     base ships them.
#
# Fast rollback for purists: enable the units again with `systemctl enable`.

set -euo pipefail

# --- 1. Bloatware / unneeded apps ------------------------------------------
bloat_packages=(
    five-or-more
    four-in-a-row
    gnome-2048
    gnome-chess
    gnome-hitori
    gnome-klotski
    gnome-lightsoff
    gnome-mahjongg
    gnome-mines
    gnome-nibbles
    gnome-robots
    gnome-sudoku
    gnome-taquin
    gnome-tetravex
    gnome-user-docs
    hitori
    iagno
    quadrapassel
    swell-foop
    tali
    # Optional media / VM extras.
    cheese
    gnome-boxes
    gnome-music
    gnome-photos
    rhythmbox
    simple-scan
    totem
    # The system-monitor extension polls CPU/RAM/network continuously inside
    # GNOME Shell. Users can install it again if they want the eye candy.
    gnome-shell-extension-system-monitor-applet
)

for pkg in "${bloat_packages[@]}"; do
    if rpm -q "$pkg" >/dev/null 2>&1; then
        echo "Removing bloatware: $pkg"
        rpm -e "$pkg" 2>/dev/null || true
    fi
done

# Budgie Atomic's store is Discover. Only drop a second GNOME Software install
# when Discover is there to replace it; never leave the desktop without a store.
if rpm -q plasma-discover >/dev/null 2>&1 && rpm -q gnome-software >/dev/null 2>&1; then
    echo "Removing duplicate store: gnome-software (Discover is present)"
    rpm -e gnome-software 2>/dev/null || true
fi

# --- 2. Disable background services & timers -------------------------------
disable_units=(
    abrtd.service
    abrt-journal-core.service
    abrt-oops.service
    abrt-vmcore.service
    abrt-xorg.service
    avahi-daemon.service
    avahi-daemon.socket
    bluetooth.service
    cups-browsed.service
    dnf-makecache.timer
    fprintd.service
    gnome-remote-desktop.service
    ModemManager.service
    NetworkManager-wait-online.service
    rhsmcertd.service
    switcheroo-control.service
    tailscaled.service
    tuned.service
    ublue-flatpak-manager.service
)

for unit in "${disable_units[@]}"; do
    if systemctl list-unit-files "$unit" >/dev/null 2>&1; then
        echo "Disabling service: $unit"
        systemctl disable "$unit" 2>/dev/null || true
    fi
done

# Budgie Atomic has no Universal Blue updater, so keep Fedora's automatic
# update timer instead of disabling it.
if systemctl cat uupd.timer >/dev/null 2>&1; then
    for unit in rpm-ostreed-automatic.timer flatpak-system-update.timer; do
        if systemctl cat "$unit" >/dev/null 2>&1; then
            echo "Disabling service (uupd replaces it): $unit"
            systemctl disable "$unit" 2>/dev/null || true
        fi
    done
else
    echo "uupd.timer not present: keeping Fedora's automatic update timers."
fi

# --- 3. Mask services that must never start, even on demand ----------------
mask_units=(
    packagekit.service
    packagekit-offline-update.service
)

for unit in "${mask_units[@]}"; do
    if systemctl list-unit-files "$unit" >/dev/null 2>&1; then
        echo "Masking service: $unit"
        systemctl mask "$unit" 2>/dev/null || true
    fi
done

# --- 4. User-level indexers (Tracker / LocalSearch) -------------------------
user_units=(
    tracker-extract-3.service
    tracker-miner-apps-3.service
    tracker-miner-fs-3.service
    tracker-miner-rss-3.service
    tracker-writeback-3.service
    localsearch-3.service
    localsearch-control-3.service
    localsearch-writeback-3.service
)

for unit in "${user_units[@]}"; do
    if systemctl --global list-unit-files "$unit" >/dev/null 2>&1; then
        echo "Masking user service: $unit"
        systemctl --global mask "$unit" 2>/dev/null || true
    fi
done

echo "Budgie optimization complete: bloatware removed, background services trimmed."
