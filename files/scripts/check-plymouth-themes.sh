#!/usr/bin/bash
# Check that a Plymouth theme really loads.
#
# The descriptor name has to match the directory (plymouth-populate-initrd looks
# for <theme>/<theme>.plymouth), the ImageDir has to exist, the plugin has to be
# installed, and the pictures the theme opens by name have to be there. A theme
# that fails any of these is dropped by plymouth in favour of its text splash,
# which at boot looks like a grey screen with three dots rather than an error.
#
# Two kinds of theme are understood:
#   two-step  Fedora's spinner layout: watermark, lock/entry/bullet and the
#             animation, throbber and progress frame sets.
#   script    the plugin runs a script that draws and loads everything itself,
#             as the PS1 boot film does.
#
# Usage: check-plymouth-themes.sh [root] [theme...]
#   root    prefix to resolve absolute ImageDir paths against (default /)
#   themes  directories to check (default: every theme under the root)
set -uo pipefail

ROOT="${1:-/}"
ROOT="${ROOT%/}"
shift || true
THEMES_DIR="$ROOT/usr/share/plymouth/themes"

failures=0
fail() {
    printf 'plymouth: %s\n' "$*" >&2
    failures=$((failures + 1))
}

setting() {
    # The first uncommented value of a key, as plymouth's own parser reads it.
    sed -n "s/^ *$2 *= *\([^ ]*\).*/\1/p" "$1" | head -1
}

# Plymouth keeps its plugins in lib64 on Fedora, in lib on some derivatives and
# in the multiarch directory on Debian and Ubuntu. A theme is only loadable
# where the module actually is, so all of them are searched, and the build host
# is searched too when a source tree is being checked.
find_plugin() {
    local module="$1" directory
    for directory in \
        "$ROOT/usr/lib64/plymouth" \
        "$ROOT/usr/lib/plymouth" \
        /usr/lib64/plymouth \
        /usr/lib/plymouth \
        "$ROOT"/usr/lib/*-linux-gnu*/plymouth \
        /usr/lib/*-linux-gnu*/plymouth; do
        if [[ -n "$directory" && -e "$directory/$module.so" ]]; then
            printf '%s\n' "$directory/$module.so"
            return 0
        fi
    done
    return 1
}

check_frames() {
    # A hole in the middle stops the animation at that frame, which looks like a
    # frozen spinner rather than an error, so continuity is checked, not just
    # the first frame.
    local directory="$1" kind="$2" minimum="$3" frame=1 last
    if [[ ! -e "$directory/$kind-0001.png" ]]; then
        (( minimum > 0 )) && fail "${directory##*/}: no $kind frames"
        return
    fi
    while [[ -e "$directory/$kind-$(printf '%04d' "$frame").png" ]]; do
        frame=$((frame + 1))
    done
    last=$((frame - 1))
    (( last >= minimum )) || fail "${directory##*/}: only $last $kind frames"
    for ((frame = 1; frame <= last; frame++)); do
        [[ -s "$directory/$kind-$(printf '%04d' "$frame").png" ]] \
            || fail "${directory##*/}: $kind frame $frame is empty"
    done
    printf 'plymouth: %s: %s frames 1-%d\n' "${directory##*/}" "$kind" "$last"
}

check_script_frames() {
    # The PS1 film names its frames by number, unpadded, in frames/, and tells
    # the script how many there are. Everything between the ends is checked so a
    # partially downloaded or partially copied set cannot ship.
    local directory="$1" declared="$2" index missing=0
    for ((index = 0; index < declared; index++)); do
        [[ -s "$directory/frames/progress-$index.png" ]] || missing=$((missing + 1))
    done
    if (( missing > 0 )); then
        fail "${directory##*/}: $missing of $declared frames are missing from frames/"
    else
        printf 'plymouth: %s: frames 0-%d\n' "${directory##*/}" "$((declared - 1))"
    fi
}

check_theme() {
    local directory="$1" name descriptor module plugin image_dir resolved
    name="$(basename "$directory")"
    descriptor="$directory/$name.plymouth"

    if [[ ! -r "$descriptor" ]]; then
        fail "$name: $name.plymouth is missing (the loader looks for the theme name)"
        return
    fi

    module="$(setting "$descriptor" ModuleName)"
    if [[ -z "$module" ]]; then
        fail "$name: no ModuleName"
    else
        plugin="$(find_plugin "$module")" || plugin=""
        [[ -n "$plugin" ]] || fail "$name: the $module plugin is not installed"
    fi

    image_dir="$(setting "$descriptor" ImageDir)"
    [[ -n "$image_dir" ]] || image_dir="/usr/share/plymouth/themes/$name"
    resolved="$ROOT$image_dir"
    if [[ ! -d "$resolved" ]]; then
        fail "$name: ImageDir $image_dir does not exist"
        return
    fi
    [[ "$(readlink -f "$resolved")" == "$(readlink -f "$directory")" ]] \
        || fail "$name: ImageDir $image_dir does not point at $directory"

    if [[ "$module" == "script" ]]; then
        local script_file script_path asset declared
        script_file="$(setting "$descriptor" ScriptFile)"
        if [[ -z "$script_file" ]]; then
            fail "$name: no ScriptFile (the script plugin draws nothing without one)"
        else
            script_path="$ROOT$script_file"
            [[ -r "$script_path" ]] || fail "$name: ScriptFile $script_file is missing"
            if [[ -r "$script_path" ]]; then
                # Textures opened by a literal name are checked one by one: the
                # plugin's Image() returns NULL for a missing file and the next
                # method call takes the script down on the first refresh.
                while read -r asset; do
                    [[ -n "$asset" ]] || continue
                    [[ -s "$resolved/$asset" ]] \
                        || fail "$name: $asset is opened by the script but missing"
                done < <(
                    grep -o 'Image("[^"]*")' "$script_path" \
                        | sed 's/Image("//; s/")$//' | sort -u
                )
                declared="$(sed -n 's/^FRAME_COUNT *= *\([0-9][0-9]*\).*/\1/p' "$script_path" | head -1)"
                if [[ -n "$declared" ]]; then
                    if [[ -d "$resolved/frames" ]]; then
                        check_script_frames "$resolved" "$declared"
                    else
                        fail "$name: frames/ is missing ($declared frames are not installed)"
                    fi
                fi
            fi
        fi
    else
        [[ -s "$resolved/watermark.png" ]] || fail "$name: watermark.png is missing"
        # lock.png is loaded before the plugin shows anything, and
        # ply_entry_load() refuses to run without entry.png and bullet.png.
        for asset in lock.png entry.png bullet.png; do
            [[ -s "$resolved/$asset" ]] \
                || fail "$name: $asset is missing (plymouth would fall back to the text splash)"
        done
        check_frames "$resolved" animation 8
        check_frames "$resolved" throbber 8
        check_frames "$resolved" progress 8
    fi

    printf 'plymouth: %s: %s via %s (%s)\n' "$name" "$module" "$image_dir" "$directory"
}

if [[ "$#" -gt 0 ]]; then
    for theme in "$@"; do
        check_theme "$THEMES_DIR/$theme"
    done
else
    for directory in "$THEMES_DIR"/*/; do
        [[ -d "$directory" ]] || continue
        check_theme "${directory%/}"
    done
fi

if (( failures > 0 )); then
    printf 'plymouth: %d problem(s) found\n' "$failures" >&2
    exit 1
fi
printf 'plymouth: every theme resolves\n'
