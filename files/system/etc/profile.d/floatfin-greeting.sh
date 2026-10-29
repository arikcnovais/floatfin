# shellcheck shell=bash
# Floatfin login greeting — the bash/zsh counterpart of the fish greeting.
#
# A login shell gets one fastfetch card (fox mascot, /usr/share/ublue-os/
# fastfetch.jsonc) and one tip. It never runs for scripts, non-interactive
# shells, or when a parent shell already greeted this session, and it respects
# Bluefin's ~/.config/no-show-user-motd opt-out.
#
# Fish shows the same card from /usr/share/fish/vendor_conf.d/fish_greeting.fish.

case "$-" in
    *i*) ;;
    *) return 0 2>/dev/null || true ;;
esac

# Login shells only. bash exposes login_shell through shopt; zsh through $-o.
if [ -n "${BASH_VERSION-}" ]; then
    shopt -q login_shell 2>/dev/null || return 0 2>/dev/null || true
elif [ -n "${ZSH_VERSION-}" ]; then
    [[ -o login ]] || return 0 2>/dev/null || true
else
    return 0 2>/dev/null || true
fi

[ -t 1 ] || return 0 2>/dev/null || true
[ -n "${UWELCOME_SHOWN-}" ] && return 0 2>/dev/null || true
[ -e "${HOME}/.config/no-show-user-motd" ] && return 0 2>/dev/null || true

if command -v fastfetch >/dev/null 2>&1; then
    # One config path for every shell; floatfin-env.sh usually sets it, but a
    # login shell that skipped profile.d still resolves the fallback here.
    _floatfin_banner_config="${FLOATFIN_FASTFETCH_CONFIG-}"
    if [ -z "$_floatfin_banner_config" ] || [ ! -r "$_floatfin_banner_config" ]; then
        if [ -r /usr/share/ublue-os/fastfetch.jsonc ]; then
            _floatfin_banner_config=/usr/share/ublue-os/fastfetch.jsonc
        elif [ -r /usr/share/ublue-os/fastfetch.json ]; then
            _floatfin_banner_config=/usr/share/ublue-os/fastfetch.json
        else
            _floatfin_banner_config=""
        fi
    fi
    # `command` bypasses any user alias for fastfetch.
    if [ -n "$_floatfin_banner_config" ]; then
        command fastfetch --config "$_floatfin_banner_config"
    else
        command fastfetch
    fi
fi
printf '  floatfin tip: type "float" for a guided tour (beginner, workbench or power)\n'
printf '  new: float shell, float integration, float fuse, float budgie\n'

UWELCOME_SHOWN=1
export UWELCOME_SHOWN
