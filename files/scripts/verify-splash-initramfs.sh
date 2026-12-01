#!/usr/bin/bash
# Prove the boot splash is really in the initramfs.
#
# `- type: initramfs` runs dracut after every other module, but a theme that is
# missing from the image, a plugin that is not installed or a plymouthd.conf
# that still names bgrt all fail silently: the machine just shows the old splash
# or a text console. Failing the build here is cheaper than finding out on boot.
set -euo pipefail

shopt -s nullglob
images=(/boot/initramfs-*.img)
if [[ "${#images[@]}" -eq 0 ]]; then
    echo "no initramfs image in /boot; the initramfs module did not run" >&2
    exit 1
fi

status=0
for image in "${images[@]}"; do
    echo "checking ${image}"

    # The theme the initramfs itself is configured to use.
    theme="$(lsinitrd -f /etc/plymouth/plymouthd.conf "${image}" 2>/dev/null \
        | sed -n 's/^ *Theme *= *\([^ ]*\).*/\1/p' | head -1)"
    if [[ -z "${theme}" ]]; then
        echo "${image}: no Theme in its plymouthd.conf" >&2
        status=1
        continue
    fi
    echo "  theme: ${theme}"
    if [[ "${theme}" != "floatfin" ]]; then
        echo "${image}: the initramfs still boots ${theme}, not floatfin" >&2
        status=1
    fi

    listing="$(lsinitrd "${image}" 2>/dev/null || true)"
    for path in \
        "usr/share/plymouth/themes/${theme}/${theme}.plymouth" \
        "usr/share/plymouth/themes/${theme}/watermark.png" \
        "usr/share/plymouth/themes/${theme}/animation-0001.png" \
        "usr/share/plymouth/themes/${theme}/animation-0048.png" \
        "usr/lib64/plymouth/two-step.so"; do
        if grep -qE "(^| )/?${path}\$" <<<"${listing}"; then
            echo "  present: ${path}"
        else
            echo "${image}: missing ${path}" >&2
            status=1
        fi
    done
done

if [[ "${status}" -ne 0 ]]; then
    echo "the Floatfin splash is not in the initramfs" >&2
    exit 1
fi
echo "the Floatfin splash is in every initramfs image"
