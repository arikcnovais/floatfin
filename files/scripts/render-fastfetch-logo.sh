#!/usr/bin/bash
set -euo pipefail

# Render the Floatfin logo into ANSI art for fastfetch.
#
# Fedora's fastfetch has no image support, so the conversion happens at build
# time: chafa when it is installed, otherwise ansi-logo.py, which needs only
# Pillow. If neither is available the shipped art is kept, and only a build
# without it falls back to the plain text wordmark.

LOGO="${FLOATFIN_LOGO:-/usr/share/pixmaps/floatfin.png}"
OUT="${FLOATFIN_LOGO_OUT:-/usr/share/floatfin/logo.ansi}"
FALLBACK="${FLOATFIN_LOGO_FALLBACK:-/usr/share/floatfin/ascii.txt}"
RENDERER="${FLOATFIN_ANSI_LOGO:-/usr/share/floatfin/ansi-logo.py}"

if [[ ! -f "$LOGO" ]]; then
    echo "error: logo not found: $LOGO" >&2
    exit 1
fi

install -d -m 755 "$(dirname "$OUT")"
tmp="$(mktemp)"
trap 'rm -f "$tmp"' EXIT

if command -v chafa >/dev/null 2>&1; then
    # Drop the cursor escape; fastfetch miscounts it when padding the logo.
    chafa --format symbols --symbols block --colors 256 --size 30x22 "$LOGO" \
        | sed 's/\x1b\[?25[lh]//g' >"$tmp"
    install -m 644 "$tmp" "$OUT"
    echo "Rendered $LOGO to $OUT with chafa."
    exit 0
fi

if [[ -r "$RENDERER" ]] && python3 -c 'import PIL' >/dev/null 2>&1; then
    python3 "$RENDERER" "$LOGO" -w 30 -o "$tmp"
    install -m 644 "$tmp" "$OUT"
    echo "Rendered $LOGO to $OUT with ansi-logo.py."
    exit 0
fi

echo "warning: neither chafa nor Pillow is available" >&2
if [[ -f "$OUT" ]]; then
    echo "keeping the shipped $OUT" >&2
elif [[ -f "$FALLBACK" ]]; then
    install -m 644 "$FALLBACK" "$OUT"
fi
