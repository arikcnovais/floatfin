#!/usr/bin/bash
# Floatfin GNOME optimization: free up RAM (idle GNOME trimmed from ~2 GB stock
# to ~1.5 GB and snappier with animations/heavy indexers off).
#
#  1. Removes RPM-installed GNOME apps that sit unused on a Bluefin/Bazzite DX
#     desktop (GNOME games, help docs, the old App Center, media/VM extras and
#     the always-polling system-monitor extension).
#     Every package is checked against the rpmdb first, so this is a safe
#     no-op on images that don't ship them.
#  2. Disables systemd services/timers that burn RAM or CPU in the background
#     for hardware/features we don't use (Bluetooth, ModemManager, ABRT,
#     printer browsing, tuned, reporting daemons, legacy update timers).
#     The Universal Blue updater (uupd.timer) is intentionally left alone:
#     it is the supported way to keep an image-only system current.
#  3. Masks PackageKit and the user-level Tracker indexers so nothing spins up
#     background package transactions or mines the filesystem on its own.
#
# Fast rollback for purists: enable the units again with `systemctl enable`.

set -euo pipefail

# --- 1. Bloatware / unneeded GNOME apps ------------------------------------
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
    # gnome-tour is deliberately NOT removed: application-rpms.yml installs it
    # for first-timers and the `float` wizard launches it from the easy tour.
    gnome-user-docs
    hitori
    iagno
    quadrapassel
    swell-foop
    tali
    gnome-software
    # Optional media / VM extras. virt-manager (virtualization.yml) covers VMs;
    # these are consumer apps that add disk and background helpers.
    cheese
    gnome-boxes
    gnome-music
    gnome-photos
    rhythmbox
    simple-scan
    totem
    # The system-monitor extension polls CPU/RAM/network continuously inside
    # gnome-shell. Users can install it again if they want the eye candy.
    gnome-shell-extension-system-monitor-applet
)

for pkg in "${bloat_packages[@]}"; do
    if rpm -q "$pkg" >/dev/null 2>&1; then
        echo "Removing bloatware: $pkg"
        rpm -e "$pkg" 2>/dev/null || true
    fi
done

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

# The stock Fedora update timers are only redundant on Universal Blue bases,
# which replace them with uupd.timer. This script also runs on the Silverblue
# edition, where no uupd exists: disabling these there would leave the image
# with no automatic updates at all. Keep them when uupd is absent.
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
# GNOME 48 renamed Tracker to LocalSearch and changed the unit names. Mask
# both generations for every user so the file indexer never wakes up.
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

echo "GNOME optimization complete: bloatware removed, background services trimmed."
