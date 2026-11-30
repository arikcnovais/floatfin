#!/usr/bin/bash
set -euo pipefail

# Comic Relief for the interface and Comic Mono for anything monospaced.
#
# Neither family is in Fedora's repositories, so they are fetched from their
# upstream projects and installed into /usr/share/fonts. The desktop defaults
# name them; when a download fails the build keeps going and fontconfig
# substitutes the closest installed face, so the desktop still starts.
#
# Overridable for testing: FONT_DEST, WORK_DIR, FONT_URL_BASE (unused otherwise).
FONT_DEST="${FONT_DEST:-/usr/share/fonts/floatfin}"
WORK_DIR="${WORK_DIR:-$(mktemp -d)}"
RELIEF_BASE="${RELIEF_BASE:-https://raw.githubusercontent.com/google/fonts/main/ofl/comicrelief}"
MONO_BASE="${MONO_BASE:-https://raw.githubusercontent.com/dtinth/comic-mono-font/master}"

cleanup() {
    [[ -n "${KEEP_WORK_DIR:-}" ]] || rm -rf "$WORK_DIR"
}
trap cleanup EXIT

warn() {
    printf 'warning: %s\n' "$*" >&2
}

# fetch <url> <destination>: a small file, retried, never fatal.
fetch() {
    local url="$1" destination="$2"

    if curl -fsSL --retry 3 -o "$destination" "$url" \
        && [[ -s "$destination" ]]; then
        return 0
    fi
    warn "could not download $url"
    rm -f "$destination"
    return 1
}

installed=0

relief="$FONT_DEST/comic-relief"
mkdir -p "$WORK_DIR/relief" "$WORK_DIR/mono"

if fetch "$RELIEF_BASE/ComicRelief-Regular.ttf" "$WORK_DIR/relief/ComicRelief-Regular.ttf" \
    && fetch "$RELIEF_BASE/ComicRelief-Bold.ttf" "$WORK_DIR/relief/ComicRelief-Bold.ttf"; then
    install -d -m 755 "$relief"
    install -m 644 "$WORK_DIR/relief/"*.ttf "$relief/"
    fetch "$RELIEF_BASE/OFL.txt" "$relief/OFL.txt" || true
    installed=$((installed + 1))
fi

mono="$FONT_DEST/comic-mono"
if fetch "$MONO_BASE/ComicMono.ttf" "$WORK_DIR/mono/ComicMono.ttf" \
    && fetch "$MONO_BASE/ComicMono-Bold.ttf" "$WORK_DIR/mono/ComicMono-Bold.ttf"; then
    install -d -m 755 "$mono"
    install -m 644 "$WORK_DIR/mono/"*.ttf "$mono/"
    fetch "$MONO_BASE/LICENSE" "$mono/LICENSE" || true
    installed=$((installed + 1))
fi

if command -v fc-cache >/dev/null 2>&1; then
    fc-cache -f "$FONT_DEST" >/dev/null 2>&1 || warn "fc-cache failed"
fi

if (( installed == 0 )); then
    warn "no Comic font could be installed; the desktop falls back to its default"
else
    echo "Comic Relief and Comic Mono installed to $FONT_DEST"
fi
