#!/usr/bin/bash
set -euo pipefail

# Render the Floatfin logo into ANSI art for fastfetch.
#
# Fedora's fastfetch has no image support, so chafa does the conversion at
# build time.

LOGO="${FLOATFIN_LOGO:-/usr/share/pixmaps/floatfin.png}"
OUT="${FLOATFIN_LOGO_OUT:-/usr/share/floatfin/logo.ansi}"
FALLBACK="${FLOATFIN_LOGO_FALLBACK:-/usr/share/floatfin/ascii.txt}"

if [[ ! -f "$LOGO" ]]; then
    echo "error: logo not found: $LOGO" >&2
    exit 1
fi

install -d -m 755 "$(dirname "$OUT")"

if ! command -v chafa >/dev/null 2>&1; then
    echo "warning: chafa is missing; fastfetch keeps the plain text logo" >&2
    [[ -f "$FALLBACK" ]] && install -m 644 "$FALLBACK" "$OUT"
    exit 0
fi

tmp="$(mktemp)"
trap 'rm -f "$tmp"' EXIT

# Drop the cursor escape; fastfetch miscounts it when padding the logo.
chafa --format symbols --symbols block --colors 256 --size 30x22 "$LOGO" \
    | sed 's/\x1b\[?25[lh]//g' >"$tmp"

install -m 644 "$tmp" "$OUT"
echo "Rendered $LOGO to $OUT with chafa."
