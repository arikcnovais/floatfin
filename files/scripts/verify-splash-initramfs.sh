#!/usr/bin/bash
# Prove the boot splash is really in the initramfs.
#
# `- type: initramfs` runs dracut after every other module, but a theme that is
# missing from the image, a plugin that is not installed or a plymouthd.conf
# that still names bgrt all fail silently: the machine just shows the old splash
# or a text console. Failing the build here is cheaper than finding out on boot.
set -euo pipefail

shopt -s nullglob
# Fedora's dracut still writes /boot/initramfs-<kver>.img when /boot is a real
# mount, but inside an image build it writes the kernel's own copy under
# /usr/lib/modules, which is the one a bootc-style deployment boots. Check both.
images=(/boot/initramfs-*.img /usr/lib/modules/*/initramfs.img)
if [[ "${#images[@]}" -eq 0 ]]; then
    echo "no initramfs image in /boot or /usr/lib/modules; the initramfs module did not run" >&2
    exit 1
fi

# One lsinitrd listing is reused for every path so the image is only unpacked
# once per check.
has_path() {
    grep -qE "(^| )/?$1\$" <<<"$2"
}

status=0
for image in "${images[@]}"; do
    echo "checking ${image}"

    # Report an unreadable image instead of letting set -e drop the build on a
    # bare permission error with no explanation.
    if [[ ! -r "${image}" ]]; then
        echo "${image}: not readable by $(id -un); the build must check it as root" >&2
        status=1
        continue
    fi

    # The theme the initramfs itself is configured to use.
    if ! config="$(lsinitrd -f /etc/plymouth/plymouthd.conf "${image}" 2>/dev/null)"
    then
        echo "${image}: could not read its plymouthd.conf" >&2
        status=1
        continue
    fi
    theme="$(sed -n 's/^ *Theme *= *\([^ ]*\).*/\1/p' <<<"${config}" | head -1)"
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
    # lock.png, entry.png and bullet.png are what two-step loads before it will
    # show anything: without them plymouth drops the theme and paints its text
    # splash. throbber-* is the boot spinner, animation-* the end animation.
    for path in \
        "usr/share/plymouth/themes/${theme}/${theme}.plymouth" \
        "usr/share/plymouth/themes/${theme}/watermark.png" \
        "usr/share/plymouth/themes/${theme}/lock.png" \
        "usr/share/plymouth/themes/${theme}/entry.png" \
        "usr/share/plymouth/themes/${theme}/bullet.png" \
        "usr/share/plymouth/themes/${theme}/animation-0001.png" \
        "usr/share/plymouth/themes/${theme}/throbber-0001.png"; do
        if has_path "${path}" "${listing}"; then
            echo "  present: ${path}"
        else
            echo "${image}: missing ${path}" >&2
            status=1
        fi
    done

    plugin=""
    for candidate in "usr/lib64/plymouth/two-step.so" "usr/lib/plymouth/two-step.so"; do
        has_path "${candidate}" "${listing}" && plugin="${candidate}" && break
    done
    if [[ -n "${plugin}" ]]; then
        echo "  present: ${plugin}"
    else
        echo "${image}: missing the two-step plugin (usr/lib64 or usr/lib)" >&2
        status=1
    fi
done

if [[ "${status}" -ne 0 ]]; then
    echo "the Floatfin splash is not in the initramfs" >&2
    exit 1
fi
echo "the Floatfin splash is in every initramfs image"
