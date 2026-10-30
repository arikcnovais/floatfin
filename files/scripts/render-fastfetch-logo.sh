#!/usr/bin/bash
set -euo pipefail

# Render the Floatfin logo into ANSI art for fastfetch.
#
# Fedora's fastfetch build links no image library, so a PNG logo cannot be
# shown directly. Rendering it with chafa at build time gives a real logo in
# the login card that works in every terminal, with no runtime dependency.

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

# chafa hides the cursor around its output; fastfetch miscounts that escape
# sequence when padding the logo, so drop it.
chafa --format symbols --symbols block --colors 256 --size 30x22 "$LOGO" \
    | sed 's/\x1b\[?25[lh]//g' >"$tmp"

install -m 644 "$tmp" "$OUT"
echo "Rendered $LOGO to $OUT with chafa."
