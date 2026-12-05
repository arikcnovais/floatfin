#!/usr/bin/bash
# Build the Floatblue live ISO inside a bootc payload container.
# Adapted from https://github.com/ondrejbudai/bootc-isos

set -exo pipefail

{ export PS4='+( ${BASH_SOURCE}:${LINENO} ): ${FUNCNAME[0]:+${FUNCNAME[0]}(): }'; } 2>/dev/null

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BASE_IMAGE=${BASE_IMAGE:?}
INSTALL_IMAGE_PAYLOAD=${INSTALL_IMAGE_PAYLOAD:?}
ISO_LABEL=${ISO_LABEL:-Floatblue-Live}

# Create the directory that /root is symlinked to
mkdir -p "$(realpath /root)"

# The payload image ships no /var/tmp (a booted system has a tmpfs there, and
# this script replaces it below). containers/storage still wants a scratch
# directory there, so the inner `podman pull` fails with "stat /var/tmp: no such
# file or directory" without this line.
mkdir -p /var/tmp

# bwrap tries to write /proc/sys/user/max_user_namespaces which is mounted as ro
# so we need to remount it as rw
mount -o remount,rw /proc/sys

# Pull the container image to be installed. During `podman build` the RUN
# container can't reach the host's container storage (Containerfile mounts can
# only reference the build context), and a bind mount wouldn't persist into the
# committed image anyway, so this always pulls into the payload's own storage,
# exactly like the titanoboa example.
podman pull "$INSTALL_IMAGE_PAYLOAD"

# The payload image is pre-loaded into container storage so Anaconda can
# install offline via --transport=containers-storage, which reads the
# expanded layer diffs. The compressed layer blobs are only needed for
# push/save, and keeping them would store every layer twice inside the ISO's
# squashfs (where zstd:19 can't shrink them further). Drop them here to cut
# several GB off the final ISO. Keep the small manifest/config blobs.
blobs_dir="$(podman info --format '{{.Store.GraphRoot}}' 2>/dev/null)/blobs/sha256"
[[ -d "$blobs_dir" ]] && find "$blobs_dir" -type f -size +1M -delete 2>/dev/null || true

# Export the payload reference so the hooks don't need to guess it from podman.
PAYLOAD_REF="${INSTALL_IMAGE_PAYLOAD#*://}"
export PAYLOAD_IMAGEREF="${PAYLOAD_REF%%:*}"
export PAYLOAD_IMAGETAG="${PAYLOAD_REF##*:}"

# Run the preinitramfs hook
"$SCRIPT_DIR/titanoboa_hook_preinitramfs.sh"

# Install dracut-live and regenerate the initramfs
dnf install -y dracut-live
kernel=$(kernel-install list --json pretty | jq -r '.[] | select(.has_kernel == true) | .version')
DRACUT_NO_XATTR=1 dracut -v --force --zstd --reproducible --no-hostonly \
    --add "dmsquash-live dmsquash-live-autooverlay" \
    "/usr/lib/modules/${kernel}/initramfs.img" "${kernel}"

# The live ISO boots via /images/pxeboot/vmlinuz + initrd.img, which titanoboa
# copies from /usr/lib/modules/<kernel>{vmlinuz,initramfs.img}. Fail the build
# now if either piece is missing.
for f in "/usr/lib/modules/${kernel}/vmlinuz" "/usr/lib/modules/${kernel}/initramfs.img"; do
    [[ -f "$f" ]] || { echo "error: required kernel file missing: $f" >&2; exit 1; }
done

# Install livesys-scripts and run the live session as GNOME. Floatblue only ships
# one desktop, but keep the detection so a future rename cannot silently pick
# the wrong livesys configuration.
dnf install -y livesys-scripts
session_file="$(find /usr/share/wayland-sessions /usr/share/xsessions \
    -maxdepth 1 -type f -not -name '*gamescope*.desktop' -name '*.desktop' \
    -printf '%f\n' -quit 2>/dev/null || true)"
case "$session_file" in
    gnome*)  livesys_session=gnome ;;
    *)
        livesys_session=gnome
        echo "warning: unexpected desktop session (${session_file:-none}); using gnome" >&2
        ;;
esac
sed -i "s/^livesys_session=.*/livesys_session=${livesys_session}/" /etc/sysconfig/livesys
systemctl enable livesys.service livesys-late.service

# Run the postrootfs hook
"$SCRIPT_DIR/titanoboa_hook_postrootfs.sh"

# image-builder needs gcdx64.efi
dnf install -y grub2-efi-x64-cdboot shim-x64

# image-builder expects the EFI directory to be in /boot/efi
# (on Fedora >= 44 the shim and grub EFI binaries live under /usr/lib/efi/)
mkdir -p /boot/efi
cp -av /usr/lib/efi/*/*/EFI /boot/efi/

# Remove fallback efi
cp -v /boot/efi/EFI/fedora/grubx64.efi /boot/efi/EFI/BOOT/fbx64.efi # remove this line if breaks bootloader

# Fail loudly if the UEFI bootchain titanoboa needs is incomplete, instead of
# silently producing an ISO that firmware cannot boot.
for f in \
    /boot/efi/EFI/BOOT/BOOTX64.EFI \
    /boot/efi/EFI/fedora/shimx64.efi \
    /boot/efi/EFI/fedora/mmx64.efi \
    /boot/efi/EFI/fedora/gcdx64.efi \
    /boot/efi/EFI/fedora/grubx64.efi; do
    [[ -f "$f" ]] || { echo "error: required EFI file missing: $f" >&2; exit 1; }
done

# Set the timezone to UTC
rm -f /etc/localtime
systemd-firstboot --timezone UTC

# / in a booted live ISO is an overlayfs with upperdir pointed somewhere under /run
# This means that /var/tmp is also technically under /run.
# /run is of course a tmpfs, but set with quite a small size.
# ostree needs quite a lot of space on /var/tmp for temporary files so /run is not enough.
# Mount a larger tmpfs to /var/tmp at boot time to avoid this issue.
#
# The unit file is quoted, so it keeps `%%`; systemd expands that to the literal
# `%` that tmpfs wants. Do not "fix" it to a single `%`: systemd would then read
# `%,` as a specifier and refuse the unit. The previous version of this unit also
# used x-systemd.graceful-option=usrquota, which only exists in systemd 258 and
# newer; on an older base the option reaches tmpfs, the mount fails, and the
# install writes its payload into the small /run overlay until it reports "No
# space left on device" - the exact failure this unit exists to prevent.
rm -rf /var/tmp
mkdir /var/tmp
cat >/etc/systemd/system/var-tmp.mount <<'EOF'
[Unit]
Description=Larger tmpfs for /var/tmp on live system

[Mount]
What=tmpfs
Where=/var/tmp
Type=tmpfs
Options=size=50%%,mode=1777,nr_inodes=1m

[Install]
WantedBy=local-fs.target
EOF
systemctl enable var-tmp.mount

# A live session has no business writing a persistent journal. Without this,
# systemd-journald keeps /var/log/journal inside the RAM-backed overlay and a
# long install fills the filesystem it is writing the payload to. Keep a small
# volatile journal so `journalctl -b` still works while installing.
mkdir -p /etc/systemd/journald.conf.d
cat >/etc/systemd/journald.conf.d/40-floatblue-live.conf <<'EOF'
[Journal]
Storage=volatile
RuntimeMaxUse=128M
RuntimeMaxFileSize=16M
SystemMaxUse=128M
SystemMaxFileSize=16M
ForwardToSyslog=no
EOF

# A crashed installer process must not leave a core dump the size of RAM in the
# overlay either. journald is already capped, so route dumps there.
mkdir -p /etc/systemd/coredump.conf.d
cat >/etc/systemd/coredump.conf.d/40-floatblue-live.conf <<'EOF'
[Coredump]
Storage=journal
ProcessSizeMax=0
EOF

# Mount /var/lib/flatpak as readonly.
# This is in order to ensure the files dont get tainted when installing them in disk.
mkdir -p /var/lib/flatpak # the bind target must exist or live boot will fail the mount
cat >/etc/systemd/system/var-lib-flatpak.mount <<'EOF'
[Mount]
Type=none
What=/var/lib/flatpak
Where=/var/lib/flatpak
Options=bind,ro

[Install]
WantedBy=multi-user.target
EOF
systemctl enable var-lib-flatpak.mount

# Copy in the iso config for image-builder
mkdir -p /usr/lib/bootc-image-builder
cat >/usr/lib/bootc-image-builder/iso.yaml <<EOF
label: "$ISO_LABEL"
grub2:
  timeout: 3
  entries:
    - name: "Launch Floatblue Installer"
      linux: "/images/pxeboot/vmlinuz quiet rhgb root=live:CDLABEL=$ISO_LABEL enforcing=0 rd.live.image"
      initrd: "/images/pxeboot/initrd.img"
    - name: "Launch Floatblue Installer (Basic Graphics Mode)"
      linux: "/images/pxeboot/vmlinuz quiet rhgb root=live:CDLABEL=$ISO_LABEL enforcing=0 rd.live.image nomodeset"
      initrd: "/images/pxeboot/initrd.img"
EOF

# Clean up dnf cache to save space
dnf clean all