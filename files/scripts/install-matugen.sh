#!/usr/bin/bash
set -euo pipefail

# Install matugen from its upstream release.
#
# matugen is not in Fedora's repositories, and a COPR for one small binary is
# more moving parts than a pinned tarball. The release API is asked first so
# the image keeps working when a new version appears; if that fails the known
# release URL is tried. If both fail the build continues: the shipped colour
# presets still apply, and only the wallpaper-driven mode is unavailable.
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
    x86_64) triple="x86_64-unknown-linux-gnu" ;;
    aarch64) triple="aarch64-unknown-linux-gnu" ;;
    *)
        echo "warning: no matugen release for $(uname -m); colours use presets" >&2
        exit 0
        ;;
esac

url=""
if command -v jq >/dev/null 2>&1; then
    api="$(curl -fsSL --retry 2 https://api.github.com/repos/InioX/matugen/releases/latest 2>/dev/null || true)"
    if [[ -n "$api" ]]; then
        url="$(printf '%s' "$api" \
            | jq -r '.assets[]?.browser_download_url' \
            | grep -E "/matugen-${triple}\.(tar\.gz|zip)$" \
            | head -1 || true)"
    fi
fi
if [[ -z "$url" ]]; then
    url="https://github.com/InioX/matugen/releases/download/v${MATUGEN_VERSION}/matugen-${triple}.tar.gz"
fi

archive="$WORK_DIR/matugen.archive"
if ! curl -fsSL --retry 3 -o "$archive" "$url"; then
    echo "warning: could not download matugen from $url; colours use presets" >&2
    exit 0
fi

install -d "$WORK_DIR/extract"
case "$url" in
    *.zip) unzip -q "$archive" -d "$WORK_DIR/extract" ;;
    *) tar -xf "$archive" -C "$WORK_DIR/extract" ;;
esac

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
    echo "matugen installed: $("$MATUGEN_DEST" --version)"
else
    echo "warning: $MATUGEN_DEST does not run; colours use presets" >&2
    rm -f "$MATUGEN_DEST"
fi
