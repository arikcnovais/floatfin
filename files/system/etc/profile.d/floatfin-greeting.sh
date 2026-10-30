# shellcheck shell=sh
# Floatfin login card.
#
# fastfetch runs once per boot, not once per terminal: the marker lives in the
# user runtime directory, so opening five terminals still shows one card.

case $- in
    *i*) ;;
    *) return 0 ;;
esac

if [ -n "${FLOATFIN_GREETING_SHOWN-}" ]; then
    return 0
fi

if [ -e "${HOME}/.config/floatfin/no-greeting" ]; then
    FLOATFIN_GREETING_SHOWN=1
    export FLOATFIN_GREETING_SHOWN
    return 0
fi

command -v fastfetch >/dev/null 2>&1 || return 0

marker_dir="${XDG_RUNTIME_DIR:-/tmp}"
marker="${marker_dir}/floatfin-greeting-${USER:-user}"
if [ -e "$marker" ]; then
    FLOATFIN_GREETING_SHOWN=1
    export FLOATFIN_GREETING_SHOWN
    return 0
fi

: >"$marker" 2>/dev/null || true
FLOATFIN_GREETING_SHOWN=1
export FLOATFIN_GREETING_SHOWN

fastfetch --config /usr/share/floatfin/fastfetch.jsonc
