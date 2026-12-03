# shellcheck shell=sh
# Cerasus login card.
#
# fastfetch runs once per boot, not once per terminal: the marker lives in the
# user runtime directory, so opening five terminals still shows one card.

case $- in
    *i*) ;;
    *) return 0 ;;
esac

if [ -n "${CERASUS_GREETING_SHOWN-}" ]; then
    return 0
fi

if [ -e "${HOME}/.config/cerasus/no-greeting" ]; then
    CERASUS_GREETING_SHOWN=1
    export CERASUS_GREETING_SHOWN
    return 0
fi

command -v fastfetch >/dev/null 2>&1 || return 0

marker_dir="${XDG_RUNTIME_DIR:-/tmp}"
marker="${marker_dir}/cerasus-greeting-${USER:-user}"
if [ -e "$marker" ]; then
    CERASUS_GREETING_SHOWN=1
    export CERASUS_GREETING_SHOWN
    return 0
fi

: >"$marker" 2>/dev/null || true
CERASUS_GREETING_SHOWN=1
export CERASUS_GREETING_SHOWN

fastfetch --config /usr/share/cerasus/fastfetch.jsonc
