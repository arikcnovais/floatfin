#!/usr/bin/bash
# Install the frames of the PS1 boot film.
#
# The film is 220 full-screen pictures, 73 MB, and it is GPL-3.0. Floatfin's own
# source is Apache-2.0, so the art is not vendored in this repository: it is
# taken from the pinned upstream commit at build time and installed beside the
# small GPL-3.0 script that does ship here. The theme directory is therefore a
# separate GPL-3.0 component, which its NOTICE spells out, and the licence
# travels with the image in /usr/share/licenses/floatfin-ps1.
#
# Pinned by commit, not by branch: the frames are the picture the splash shows,
# so a silent change upstream must not change what a build looks like.
set -euo pipefail

DEST="${PS1_THEME_DIR:-/usr/share/plymouth/themes/floatfin-ps1}"
FRAMES="$DEST/frames"
REF="${PS1_REF:-c0fdab4a382cc0ebe5ac625b8fb02f02dc0d7ed6}"
ARCHIVE="${PS1_ARCHIVE:-https://github.com/MrE8065/PSLinux/archive/$REF.tar.gz}"
LICENCES="${PS1_LICENCES:-/usr/share/licenses/floatfin-ps1}"
FRAME_COUNT=220

die() {
    printf 'floatfin-ps1: %s\n' "$*" >&2
    exit 1
}

say() {
    printf 'floatfin-ps1: %s\n' "$*"
}

# The script and the notices come from the image itself; only the art is
# downloaded, so a half-installed theme is never created.
[[ -r "$DEST/floatfin-ps1.script" ]] || die "$DEST/floatfin-ps1.script is missing; the theme files are not in this image"
[[ -r "$DEST/COPYING" ]] || die "$DEST/COPYING is missing"

if [[ -s "$FRAMES/progress-$((FRAME_COUNT - 1)).png" ]]; then
    say "the frames are already installed"
else
    command -v curl >/dev/null 2>&1 || die "curl is not installed; it is needed to fetch the frames"
    command -v tar >/dev/null 2>&1 || die "tar is not installed; it is needed to unpack the frames"

    work="$(mktemp -d)"
    trap 'rm -rf "$work"' EXIT

    curl -fsSL --retry 3 -o "$work/pslinux.tar.gz" "$ARCHIVE" \
        || die "could not download the frames from $ARCHIVE"

    mkdir -p "$work/src"
    tar -xzf "$work/pslinux.tar.gz" -C "$work/src" --strip-components=1 \
        || die "$ARCHIVE did not contain a tarball"

    source_dir="$work/src/pslinux/frames"
    [[ -d "$source_dir" ]] || die "the archive has no pslinux/frames directory"

    missing=0
    for ((index = 0; index < FRAME_COUNT; index++)); do
        [[ -s "$source_dir/progress-$index.png" ]] || missing=$((missing + 1))
    done
    if (( missing > 0 )); then
        die "$missing of $FRAME_COUNT frames are missing at $REF"
    fi

    # Replaced as a directory so a rerun cannot leave a stale frame behind.
    rm -rf "$FRAMES"
    mkdir -p "$FRAMES"
    cp -a "$source_dir"/progress-*.png "$FRAMES/"
    say "installed $FRAME_COUNT frames in $FRAMES"
fi

# Fedora installs third-party licences under /usr/share/licenses, and the GPL
# requires the licence to travel with the work in the image.
install -d -m 755 "$LICENCES"
install -m 644 "$DEST/COPYING" "$LICENCES/LICENSE"
install -m 644 "$DEST/NOTICE" "$LICENCES/NOTICE"

if [[ -s "$FRAMES/progress-0.png" && -s "$FRAMES/progress-$((FRAME_COUNT - 1)).png" ]]; then
    say "the PS1 boot film is installed"
else
    die "the frames did not install"
fi
