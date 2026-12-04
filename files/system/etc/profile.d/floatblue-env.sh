# shellcheck shell=sh
# Floatblue environment, shared by bash and zsh, login and non-login shells.
#
# Environment only. Aliases and shell-specific initialisation live in
# /etc/profile.d/floatblue-shell.sh (bash/zsh), /etc/zsh/floatblue.zsh and
# /etc/fish/conf.d/floatblue.fish.
#
# Opt-outs, all per-user:
#   ~/.config/floatblue/no-greeting   skip the login card
#   ~/.config/floatblue/no-aliases    skip the alias layer

if [ -n "${FLOATBLUE_ENV_LOADED-}" ]; then
    :
else
    FLOATBLUE_ENV_LOADED=1
    export FLOATBLUE_ENV_LOADED

    # User-owned tool directories come first so a local install wins over the
    # system copy. This is the normal pattern on an immutable system.
    case ":${PATH}:" in
        *":${HOME}/.local/bin:"*) ;;
        *) PATH="${HOME}/.local/bin:${PATH}" ;;
    esac
    export PATH

    # Editors and pagers that exist on a stock Floatblue image.
    if command -v nano >/dev/null 2>&1; then
        EDITOR="${EDITOR:-nano}"
        VISUAL="${VISUAL:-$EDITOR}"
        export EDITOR VISUAL
    fi
    PAGER="${PAGER:-less}"
    LESS="${LESS:--R}"
    export PAGER LESS

    # Modern CLI defaults.
    #
    # Colour with a job: the listing (eza) keeps directories blue and
    # executables green, the picker (fzf) highlights in the same blue the prompt
    # uses, and bat reads the terminal palette through the ansi theme instead of
    # imposing colours of its own. Nothing recolours the output of the program
    # you ran; a build log stays a build log.
    BAT_THEME="${BAT_THEME:-ansi}"
    EZA_ICON_SPACING="${EZA_ICON_SPACING:-2}"
    EZA_COLORS="${EZA_COLORS:-di=1;34:ex=1;32:ln=1;36:fi=37:pi=33:so=35:bd=33:cd=33:or=1;31:ur=4;33:uw=4;33:ue=4;31:sn=36}"
    FZF_DEFAULT_OPTS="${FZF_DEFAULT_OPTS:---height 40% --layout=reverse --border=rounded --info=inline --color=fg:7,bg:0,hl:12,fg+:15,bg+:0,hl+:12,info:14,border:8,prompt:12,pointer:12,marker:11,spinner:14,header:6}"
    export BAT_THEME EZA_ICON_SPACING EZA_COLORS FZF_DEFAULT_OPTS

    # Keep man pages readable in any terminal.
    MANPAGER="${MANPAGER:-less -R}"
    export MANPAGER
fi
