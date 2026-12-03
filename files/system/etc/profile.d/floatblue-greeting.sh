# shellcheck shell=sh
# Floatblue login card.
#
# fastfetch runs once per boot, not once per terminal: the marker lives in the
# user runtime directory, so opening five terminals still shows one card.

case $- in
    *i*) ;;
    *) return 0 ;;
esac

if [ -n "${FLOATBLUE_GREETING_SHOWN-}" ]; then
    return 0
fi

if [ -e "${HOME}/.config/floatblue/no-greeting" ]; then
    FLOATBLUE_GREETING_SHOWN=1
    export FLOATBLUE_GREETING_SHOWN
    return 0
fi

command -v fastfetch >/dev/null 2>&1 || return 0

marker_dir="${XDG_RUNTIME_DIR:-/tmp}"
marker="${marker_dir}/floatblue-greeting-${USER:-user}"
if [ -e "$marker" ]; then
    FLOATBLUE_GREETING_SHOWN=1
    export FLOATBLUE_GREETING_SHOWN
    return 0
fi

: >"$marker" 2>/dev/null || true
FLOATBLUE_GREETING_SHOWN=1
export FLOATBLUE_GREETING_SHOWN

fastfetch --config /usr/share/floatblue/fastfetch.jsonc
