#!/usr/bin/bash
# Prove the boot splash is really in the initramfs.
#
# `- type: initramfs` runs dracut after every other module, but a theme that is
# missing from the image, a plugin that is not installed or a plymouthd.conf
# that still names bgrt all fail silently: the machine just shows the old splash
# or a text console. Failing the build here is cheaper than finding out on boot.
set -euo pipefail

EXPECTED_THEME="${FLOATBLUE_SPLASH_THEME:-floatblue-glitch}"
THEMES_DIR="${FLOATBLUE_THEMES_DIR:-/usr/share/plymouth/themes}"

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
    if [[ "${theme}" != "${EXPECTED_THEME}" ]]; then
        echo "${image}: the initramfs still boots ${theme}, not ${EXPECTED_THEME}" >&2
        status=1
    fi

    # Which plugin the theme needs decides which files have to be inside the
    # image: a script theme draws the screen from its own pictures, a two-step
    # theme needs the spinner set Fedora's plugin loads by name.
    descriptor="${THEMES_DIR}/${theme}/${theme}.plymouth"
    module=""
    if [[ -r "${descriptor}" ]]; then
        module="$(sed -n 's/^ *ModuleName *= *\([^ ]*\).*/\1/p' "${descriptor}" | head -1)"
    fi
    if [[ -z "${module}" ]]; then
        echo "${image}: ${descriptor} is missing or has no ModuleName" >&2
        status=1
        continue
    fi
    echo "  plugin: ${module}"

    assets=("usr/share/plymouth/themes/${theme}/${theme}.plymouth")
    case "${module}" in
        script)
            # A script theme draws whatever its script names, so the list comes
            # out of the script itself: a picture it asks for and the initramfs
            # does not carry is a splash that freezes on the previous frame,
            # with nothing on screen to say why.
            assets+=("usr/share/plymouth/themes/${theme}/${theme}.script")
            script_file="${THEMES_DIR}/${theme}/${theme}.script"
            if [[ -r "${script_file}" ]]; then
                mapfile -t -O "${#assets[@]}" assets < <(
                    sed -n 's/.*Image("\([^"]*\)").*/\1/p' "${script_file}" \
                        | sort -u \
                        | sed "s|^|usr/share/plymouth/themes/${theme}/|"
                )
            else
                echo "${image}: ${script_file} is missing" >&2
                status=1
            fi
            ;;
        two-step)
            # lock.png, entry.png and bullet.png are what two-step loads before
            # it will show anything; throbber-* is the boot spinner.
            # The watermark is the one file Floatblue brands, and both names
            # have to survive into the image: the theme asks for watermark.png,
            # the Silverblue base asks for silverblue-watermark.png.
            assets+=(
                "usr/share/plymouth/themes/${theme}/watermark.png"
                "usr/share/plymouth/themes/${theme}/silverblue-watermark.png"
                "usr/share/plymouth/themes/${theme}/lock.png"
                "usr/share/plymouth/themes/${theme}/entry.png"
                "usr/share/plymouth/themes/${theme}/bullet.png"
                "usr/share/plymouth/themes/${theme}/animation-0001.png"
                "usr/share/plymouth/themes/${theme}/throbber-0001.png"
            )
            ;;
    esac

    listing="$(lsinitrd "${image}" 2>/dev/null || true)"
    for path in "${assets[@]}"; do
        if has_path "${path}" "${listing}"; then
            echo "  present: ${path}"
        else
            echo "${image}: missing ${path}" >&2
            status=1
        fi
    done

    plugin=""
    for candidate in \
        "usr/lib64/plymouth/${module}.so" \
        "usr/lib/plymouth/${module}.so" \
        "usr/lib/x86_64-linux-gnu/plymouth/${module}.so" \
        "usr/lib/aarch64-linux-gnu/plymouth/${module}.so"; do
        has_path "${candidate}" "${listing}" && plugin="${candidate}" && break
    done
    if [[ -n "${plugin}" ]]; then
        echo "  present: ${plugin}"
    else
        # plymouth-populate-initrd exits non-zero when the plugin is missing and
        # dracut keeps going, so the image ends up with no theme at all.
        echo "${image}: missing the ${module} plugin (usr/lib64, usr/lib or the multiarch lib directory)" >&2
        status=1
    fi
done

if [[ "${status}" -ne 0 ]]; then
    echo "the Floatblue splash is not in the initramfs" >&2
    exit 1
fi
echo "the Floatblue splash is in every initramfs image"
