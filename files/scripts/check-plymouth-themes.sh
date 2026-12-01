#!/usr/bin/bash
# Check that a Plymouth theme really loads: the descriptor name has to match the
# directory (plymouth-populate-initrd looks for <theme>/<theme>.plymouth), the
# ImageDir has to exist, the plugin has to be installed, and the animation and
# progress frames have to be numbered without gaps, because the loader stops at
# the first missing one and leaves a blank splash.
#
# Usage: check-plymouth-themes.sh [root] [theme...]
#   root    prefix to resolve absolute ImageDir paths against (default /)
#   themes  directories to check (default: every theme under the root)
set -uo pipefail

ROOT="${1:-/}"
ROOT="${ROOT%/}"
shift || true
THEMES_DIR="$ROOT/usr/share/plymouth/themes"
PLUGINS_DIR="$ROOT/usr/lib64/plymouth"

failures=0
fail() {
    printf 'plymouth: %s\n' "$*" >&2
    failures=$((failures + 1))
}

setting() {
    # The first uncommented value of a key, as plymouth's own parser reads it.
    sed -n "s/^ *$2 *= *\([^ ]*\).*/\1/p" "$1" | head -1
}

check_theme() {
    local dir="$1"
    local name
    name="$(basename "$dir")"
    local descriptor="$dir/$name.plymouth"

    [[ -r "$descriptor" ]] || {
        fail "$name: $name.plymouth is missing (the loader looks for the theme name)"
        return
    }

    local module plugin
    module="$(setting "$descriptor" ModuleName)"
    [[ -n "$module" ]] || fail "$name: no ModuleName"
    if [[ -n "$module" ]]; then
        # When checking a source tree the plugin lives on the build host, not
        # under the root that is being verified.
        plugin=""
        for candidate in "$PLUGINS_DIR/$module.so" \
            "$ROOT/usr/lib/plymouth/$module.so" \
            "/usr/lib64/plymouth/$module.so" "/usr/lib/plymouth/$module.so"; do
            [[ -e "$candidate" ]] && plugin="$candidate" && break
        done
        [[ -n "$plugin" ]] \
            || fail "$name: the $module plugin is not installed ($PLUGINS_DIR/$module.so)"
    fi

    local image_dir
    image_dir="$(setting "$descriptor" ImageDir)"
    [[ -n "$image_dir" ]] || image_dir="/usr/share/plymouth/themes/$name"
    local resolved="$ROOT$image_dir"
    [[ -d "$resolved" ]] || {
        fail "$name: ImageDir $image_dir does not exist"
        return
    }
    if [[ "$(readlink -f "$resolved")" != "$(readlink -f "$dir")" ]]; then
        fail "$name: ImageDir $image_dir does not point at $dir"
    fi

    [[ -s "$resolved/watermark.png" ]] || fail "$name: watermark.png is missing"

    # The two-step plugin loads lock.png before it shows anything and
    # ply_entry_load() refuses to run without entry.png and bullet.png. A theme
    # missing one of them is dropped and plymouth paints its text splash
    # instead, which is the grey screen with three dots at boot.
    local asset
    for asset in lock.png entry.png bullet.png; do
        [[ -s "$resolved/$asset" ]] \
            || fail "$name: $asset is missing (plymouth would fall back to the text splash)"
    done

    local kind frame
    for kind in animation throbber progress; do
        if [[ ! -e "$resolved/$kind-0001.png" ]]; then
            [[ "$kind" == "animation" ]] && fail "$name: no $kind frames"
            continue
        fi
        frame=1
        while [[ -e "$resolved/$kind-$(printf '%04d' "$frame").png" ]]; do
            frame=$((frame + 1))
        done
        local last=$((frame - 1))
        [[ "$last" -ge 8 ]] || fail "$name: only $last $kind frames"
        # A hole in the middle stops the animation at that frame, which looks
        # like a frozen spinner rather than an error.
        for ((frame = 1; frame <= last; frame++)); do
            [[ -s "$resolved/$kind-$(printf '%04d' "$frame").png" ]] \
                || fail "$name: $kind frame $frame is empty"
        done
        printf 'plymouth: %s: %s frames 1-%d\n' "$name" "$kind" "$last"
    done

    printf 'plymouth: %s: %s via %s (%s)\n' "$name" "$module" "$image_dir" "$dir"
}

if [[ "$#" -gt 0 ]]; then
    for theme in "$@"; do
        check_theme "$THEMES_DIR/$theme"
    done
else
    for dir in "$THEMES_DIR"/*/; do
        [[ -d "$dir" ]] || continue
        check_theme "${dir%/}"
    done
fi

if [[ "$failures" -gt 0 ]]; then
    printf 'plymouth: %d problem(s) found\n' "$failures" >&2
    exit 1
fi
printf 'plymouth: every theme resolves\n'
