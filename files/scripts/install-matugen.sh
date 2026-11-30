#!/usr/bin/bash
set -euo pipefail

# Install matugen from its upstream release.
#
# matugen is not in Fedora's repositories, and a COPR for one small binary is
# more moving parts than a pinned tarball. Upstream renamed its archives in
# v4: releases ship `matugen-<version>-<arch>.tar.gz` (x86_64 only so far),
# while older tags used `matugen-<arch>-unknown-linux-gnu.tar.gz`. Both
# spellings are tried, newest tag first, so a rename cannot break the build
# again. If nothing downloads, the build continues: the shipped presets still
# apply and only wallpaper-driven colours are unavailable.
#
# Overridable for testing: MATUGEN_VERSION, MATUGEN_DEST, WORK_DIR.
MATUGEN_VERSION="${MATUGEN_VERSION:-4.2.0}"
MATUGEN_DEST="${MATUGEN_DEST:-/usr/bin/matugen}"
WORK_DIR="${WORK_DIR:-$(mktemp -d)}"

cleanup() {
    [[ -n "${KEEP_WORK_DIR:-}" ]] || rm -rf "$WORK_DIR"
}
trap cleanup EXIT

if [[ -x "$MATUGEN_DEST" ]]; then
    echo "matugen already installed: $("$MATUGEN_DEST" --version 2>/dev/null || echo unknown)"
    exit 0
fi

case "$(uname -m)" in
    x86_64 | amd64) arch=x86_64 ;;
    aarch64 | arm64) arch=aarch64 ;;
    *)
        echo "warning: no matugen release for $(uname -m); colours use presets" >&2
        exit 0
        ;;
esac

# The latest tag, from the redirect of /releases/latest. Falls back to the
# pinned version when the API or the redirect is unavailable.
tag="v${MATUGEN_VERSION}"
latest="$(curl -fsSL -o /dev/null -w '%{url_effective}' \
    https://github.com/InioX/matugen/releases/latest 2>/dev/null || true)"
case "$latest" in
    */tag/v*) tag="${latest##*/}" ;;
esac
version="${tag#v}"

archive="$WORK_DIR/matugen.archive"
url=""
for candidate in \
    "https://github.com/InioX/matugen/releases/download/${tag}/matugen-${version}-${arch}.tar.gz" \
    "https://github.com/InioX/matugen/releases/download/${tag}/matugen-${arch}-unknown-linux-gnu.tar.gz" \
    "https://github.com/InioX/matugen/releases/download/v${MATUGEN_VERSION}/matugen-${MATUGEN_VERSION}-${arch}.tar.gz" \
    "https://github.com/InioX/matugen/releases/download/v${MATUGEN_VERSION}/matugen-${arch}-unknown-linux-gnu.tar.gz"; do
    if curl -fsSL --retry 3 -o "$archive" "$candidate"; then
        url="$candidate"
        break
    fi
done

if [[ -z "$url" ]]; then
    echo "warning: no matugen archive for ${arch} in ${tag}; colours use presets" >&2
    exit 0
fi

install -d "$WORK_DIR/extract"
tar -xf "$archive" -C "$WORK_DIR/extract"

binary=""
while IFS= read -r candidate; do
    binary="$candidate"
    break
done < <(find "$WORK_DIR/extract" -type f -name matugen -perm -u+x)
if [[ -z "$binary" ]]; then
    while IFS= read -r candidate; do
        binary="$candidate"
        break
    done < <(find "$WORK_DIR/extract" -type f -name matugen)
fi
if [[ -z "$binary" ]]; then
    echo "warning: matugen archive did not contain a binary; colours use presets" >&2
    exit 0
fi

install -D -m 755 "$binary" "$MATUGEN_DEST"
if "$MATUGEN_DEST" --version >/dev/null 2>&1; then
    echo "matugen installed: $("$MATUGEN_DEST" --version) from $url"
else
    echo "warning: $MATUGEN_DEST does not run; colours use presets" >&2
    rm -f "$MATUGEN_DEST"
fi
