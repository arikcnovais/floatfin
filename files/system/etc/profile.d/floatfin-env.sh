# shellcheck shell=sh
# Floatfin environment — shared by bash and zsh, login and non-login shells.
#
# Environment only. Aliases and shell-specific initialisation live in
# /etc/profile.d/floatfin-shell.sh (bash/zsh), /etc/zsh/floatfin.zsh and
# /etc/fish/conf.d/floatfin.fish.
#
# Opt-outs, all per-user:
#   ~/.config/floatfin/no-greeting   skip the login card
#   ~/.config/floatfin/no-aliases    skip the alias layer

if [ -n "${FLOATFIN_ENV_LOADED-}" ]; then
    :
else
    FLOATFIN_ENV_LOADED=1
    export FLOATFIN_ENV_LOADED

    # User-owned tool directories come first so a local install wins over the
    # system copy. This is the normal pattern on an immutable system.
    case ":${PATH}:" in
        *":${HOME}/.local/bin:"*) ;;
        *) PATH="${HOME}/.local/bin:${PATH}" ;;
    esac
    export PATH

    # Editors and pagers that exist on a stock Floatfin image.
    if command -v nano >/dev/null 2>&1; then
        EDITOR="${EDITOR:-nano}"
        VISUAL="${VISUAL:-$EDITOR}"
        export EDITOR VISUAL
    fi
    PAGER="${PAGER:-less}"
    LESS="${LESS:--R}"
    export PAGER LESS

    # Modern CLI defaults.
    BAT_THEME="${BAT_THEME:-ansi}"
    EZA_ICON_SPACING="${EZA_ICON_SPACING:-2}"
    FZF_DEFAULT_OPTS="${FZF_DEFAULT_OPTS:---height 40% --layout=reverse --border=rounded --info=inline}"
    export BAT_THEME EZA_ICON_SPACING FZF_DEFAULT_OPTS

    # Keep man pages readable in any terminal.
    MANPAGER="${MANPAGER:-less -R}"
    export MANPAGER
fi
