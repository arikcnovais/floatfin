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
# LVM, and give the layout a /boot that satisfies the bootc payload. The profile
# is matched on os-release's ID=floatblue; the conf.d file is the fallback when
# a future Anaconda changes profile detection.
mkdir -p /etc/anaconda/profile.d /etc/anaconda/conf.d
cat >/etc/anaconda/profile.d/floatblue.conf <<'EOF'
[Profile]
profile_id = floatblue

[Profile Detection]
os_id = floatblue

[Bootloader]
efi_dir = fedora

[Storage]
default_scheme = PLAIN
default_partitioning =
    /     (min 15 GiB, max 70 GiB)
    /boot (size 1 GiB)
    /home (min 500 MiB, free 50 GiB)
EOF

cat >/etc/anaconda/conf.d/99-floatblue-partitioning.conf <<'EOF'
[Storage]
default_scheme = PLAIN
default_partitioning =
    /     (min 15 GiB, max 70 GiB)
    /boot (size 1 GiB)
    /home (min 500 MiB, free 50 GiB)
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

# Start from a clean disk. Anaconda refuses to lay out automatic partitions on
# a disk that still carries an old partition table or filesystem signatures,
# which is why the same disk used to have to be wiped in GParted first. zerombr
# clears an invalid label, clearpart initialises a fresh GPT on the disks the
# user selects in the storage spoke, and --initlabel drops the old signatures.
# The disk the installer boots from is not offered as a target.
#
# This is destructive to the selected disk, as installing an operating system
# is expected to be. Disconnect drives that must keep their data.
zerombr
clearpart --all --initlabel --disklabel=gpt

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
    c) Clear it in the installer's storage options.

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

# Relabel the boot partition so rescue entries can find it.
#
# The label only exists on ext4. Anaconda picks ext4 for /boot with the PLAIN
# scheme, but a user can choose Btrfs or XFS in the storage spoke, and an
# unconditional e2label then fails the whole installation at the last step.
# Warn and continue instead; the label is a rescue convenience, not a
# requirement.
%pre-install --erroronfail --log=/tmp/floatblue_repartitioning.log
set -x
xboot_dev=\$(findmnt -o SOURCE --nofsroot --noheadings -f --target /mnt/sysroot/boot || true)
if [[ -z \$xboot_dev ]]; then
  echo "WARNING: /boot is not a separate filesystem; nothing to label"
  exit 0
fi
xboot_fstype=\$(blkid -o value -s TYPE "\$xboot_dev" 2>/dev/null || true)
if [[ "\$xboot_fstype" == "ext4" ]]; then
  e2label "\$xboot_dev" "floatblue_xboot"
else
  echo "WARNING: /boot is \${xboot_fstype:-unknown}, not ext4; skipping e2label"
fi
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
