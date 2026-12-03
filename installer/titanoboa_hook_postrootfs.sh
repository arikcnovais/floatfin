#!/usr/bin/env bash
# Adapted from the titanoboa / Universal Blue live ISO examples.
#
# Prepares the Floatblue payload to boot as a live installer: adds Anaconda,
# installs the Floatblue container through ostreecontainer, and trims services
# that should not run from the live session.

set -exo pipefail

source /etc/os-release

# Remove all versionlocks, in order to avoid dependency issues
dnf -qy versionlock clear || true

# Install Anaconda
dnf install -qy --enable-repo=fedora-cisco-openh264 --allowerasing firefox anaconda-live libblockdev-{btrfs,lvm,dm}

mkdir -p /var/lib/rpm-state # Needed for Anaconda Web UI

# Default the installer's automatic partitioning to plain partitions instead of
# LVM. Loaded as a custom Anaconda configuration file (later than the default
# anaconda.conf), so automatic partitioning creates standard partitions.
# Users can still choose LVM, Btrfs, or a custom layout in the storage spoke.
mkdir -p /etc/anaconda/conf.d
cat >/etc/anaconda/conf.d/99-floatblue-partitioning.conf <<EOF
[Storage]
default_scheme = PLAIN
EOF

# Utilities for displaying the BitLocker warning dialog
dnf install -qy --setopt=install_weak_deps=0 qrencode yad

# Variables
imageref="${PAYLOAD_IMAGEREF:-$(podman images --format '{{ index .Names 0 }}\n' 'floatblue*' | head -1)}"
imageref="${imageref##*://}"
imageref="${imageref%%:*}"
imagetag="${PAYLOAD_IMAGETAG:-$(podman images --format '{{ .Tag }}\n' "$imageref" | head -1)}"
imagetag="${imagetag##*:}"

# Anaconda profile
: ${VARIANT_ID:=$ID}

if [[ -n "${VERSION_CODENAME:-}" ]]; then
    echo "Floatblue release $VERSION_ID ($VERSION_CODENAME)" >/etc/system-release
else
    echo "Floatblue release $VERSION_ID" >/etc/system-release
fi

# Default Kickstart
cat <<EOF >>/usr/share/anaconda/interactive-defaults.ks

# Check if there is a bitlocker partition and ask the user to disable it
%pre --erroronfail --log=/tmp/floatblue_detect_bitlocker.log
DOCS_QR=/tmp/detect_bitlocker_qr.png
IS_BITLOCKER=\$(lsblk -o FSTYPE --json | jq '.blockdevices | map(select(.fstype == "BitLocker")) | . != []')
{ WARNING_MSG="\$(</dev/stdin)"; } << 'WARNINGEOF'
<span size="x-large">Windows Bitlocker partition detected</span>

It might interrupt the installation process.
In such case, please, do <b>one</b> of the following:
    a) Disconnect its storage drive.
    b) Disable Bitlocker in Windows.
    c) Delete it with GParted.

Do you wish to continue?
WARNINGEOF

if [[ \$IS_BITLOCKER =~ true ]]; then
    qrencode -o \$DOCS_QR "https://www.wikihow.com/Turn-Off-BitLocker"
    _EXITLOCK=1
    _RETCODE=0
    while [[ \$_EXITLOCK -ne 0 ]]; do
        run0 --user=liveuser yad \
            --on-top \
            --timeout=10 \
            --image=\$DOCS_QR \
            --text="\$WARNING_MSG" \
            --button="Yes, I'm aware, continue":0 --button="Cancel installation":10
        _RETCODE=\$?
        case \$_RETCODE in
            0) _EXITLOCK=0; ;;
            10) _EXITLOCK=0; pkill liveinst; pkill firefox; exit 0 ;;
        esac
    done
fi
%end

# Remove the efi dir, must match efi_dir from the profile config
%pre-install --erroronfail
rm -rf /mnt/sysroot/boot/efi/EFI/fedora
%end

# Relabel the boot partition so rescue entries can find it
%pre-install --erroronfail --log=/tmp/floatblue_repartitioning.log
set -x
xboot_dev=\$(findmnt -o SOURCE --nofsroot --noheadings -f --target /mnt/sysroot/boot)
if [[ -z \$xboot_dev ]]; then
  echo "ERROR: xboot_dev not found"
  exit 1
fi
e2label "\$xboot_dev" "floatblue_xboot"
%end

# Open a dialog with the installation logs
%onerror
run0 --user=liveuser yad \
    --timeout=0 \
    --text-info \
    --no-buttons \
    --width=600 \
    --height=400 \
    --text="An error occurred while installing Floatblue. Please report this issue to the developers." \
    < /tmp/anaconda.log
%end

ostreecontainer --url=$imageref:$imagetag --transport=containers-storage --no-signature-verification
%include /usr/share/anaconda/post-scripts/floatblue-install-configure-upgrade.ks
EOF

mkdir -p /usr/share/anaconda/post-scripts

# Switch to the Floatblue container image on disk
cat <<EOF >/usr/share/anaconda/post-scripts/floatblue-install-configure-upgrade.ks
%post --erroronfail --log=/tmp/floatblue_bootc-switch.log
bootc switch --mutate-in-place --enforce-container-sigpolicy --transport registry $imageref:$imagetag
%end
EOF

### Livecds runtime tweaks ###

# Disable services
(
    set +e
    for s in \
        rpm-ostree-countme.service \
        tailscaled.service \
        bootloader-update.service \
        rpm-ostreed-automatic.timer \
        uupd.timer \
        flatpak-add-fedora-repos.service \
        greenboot-set-rollback-trigger.service \
        greenboot-healthcheck.service \
        switcheroo-control.service; do
        if systemctl list-unit-files "$s" >/dev/null 2>&1; then
            systemctl disable "$s"
        fi
    done

    for s in \
        podman-auto-update.timer; do
        if systemctl --global list-unit-files "$s" >/dev/null 2>&1; then
            systemctl --global disable "$s"
        fi
    done
)

### Desktop-environment specific tweaks ###

# Floatblue ships GNOME only. Keep the variable so the livesys configuration is
# explicit and cannot be inferred incorrectly from a future session file.
desktop_env=gnome

# Don't check for verified image
rm -vf /etc/profile.d/verify_motd.sh

rm -f /usr/bin/rpm-ostree # Should never under any circumstance be run on the live ISO

# Install GParted so users can edit disks from the live session
dnf -yq install gparted
