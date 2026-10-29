# shellcheck shell=sh
# Floatfin environment — shared by bash and zsh, login and non-login shells.
#
# Fedora sources /etc/profile.d/*.sh from /etc/profile (login shells) and from
# /etc/bashrc and /etc/zshrc (interactive shells), so one file covers all four
# cases. Plain POSIX sh syntax only: /etc/zshrc sources this file with
# `emulate -L ksh`, and sh login shells read it too.
#
# This file sets environment only. Aliases, prompts and shell plugins live in
# /etc/profile.d/floatfin-shell.sh (bash/zsh) and
# /etc/fish/conf.d/floatfin.fish (fish).
#
# Opt-outs, all per-user:
#   ~/.config/floatfin/no-aliases   skip the alias layer
#   ~/.config/no-show-user-motd     skip the login greeting

if [ -n "${FLOATFIN_ENV_LOADED-}" ]; then
    :
else
    FLOATFIN_ENV_LOADED=1
    export FLOATFIN_ENV_LOADED

    # --- PATH: user-owned tool directories ---------------------------------
    # Homebrew, pip --user, cargo and friends all land in the home directory on
    # an atomic system. ~/.local/bin first, so a user override always wins.
    _floatfin_path_prepend() {
        case ":${PATH}:" in
            *":$1:"*) ;;
            *) PATH="$1:${PATH}" ;;
        esac
    }
    for _floatfin_dir in "${HOME}/.local/bin" "${HOME}/bin"; do
        [ -d "$_floatfin_dir" ] && _floatfin_path_prepend "$_floatfin_dir"
    done

    # --- Homebrew ----------------------------------------------------------
    # Bluefin and Floatite ship it; the Silverblue and Budgie editions install
    # it through ublue-brew. brew's own shellenv is the supported way to get
    # HOMEBREW_PREFIX, MANPATH and INFOPATH right, and setting the prefix
    # marker keeps this from running twice in nested shells.
    if [ -z "${HOMEBREW_PREFIX-}" ]; then
        for _floatfin_brew in /home/linuxbrew/.linuxbrew/bin/brew /opt/homebrew/bin/brew; do
            if [ -x "$_floatfin_brew" ]; then
                eval "$("$_floatfin_brew" shellenv)"
                break
            fi
        done
    fi

    # --- Login banner ------------------------------------------------------
    # One config path for bash, zsh, fish and `float fetch`. The JSONC file is
    # what Floatfin ships; the JSON fallback covers a base image (or an older
    # Floatfin) that only has the plain file.
    if [ -z "${FLOATFIN_FASTFETCH_CONFIG-}" ]; then
        if [ -r /usr/share/ublue-os/fastfetch.jsonc ]; then
            FLOATFIN_FASTFETCH_CONFIG=/usr/share/ublue-os/fastfetch.jsonc
        elif [ -r /usr/share/ublue-os/fastfetch.json ]; then
            FLOATFIN_FASTFETCH_CONFIG=/usr/share/ublue-os/fastfetch.json
        fi
        [ -n "${FLOATFIN_FASTFETCH_CONFIG-}" ] && export FLOATFIN_FASTFETCH_CONFIG
    fi

    # --- Prompt configuration ----------------------------------------------
    # Starship is not packaged in Fedora, so only point it at the image config
    # when it exists and the user has not written their own.
    if [ -z "${STARSHIP_CONFIG-}" ] && [ -r /etc/starship.toml ] \
        && [ ! -f "${XDG_CONFIG_HOME:-${HOME}/.config}/starship.toml" ]; then
        STARSHIP_CONFIG=/etc/starship.toml
        export STARSHIP_CONFIG
    fi

    # --- Small, unsurprising defaults --------------------------------------
    if [ -z "${EDITOR-}" ]; then
        if command -v hx >/dev/null 2>&1; then
            EDITOR=hx
        elif command -v vi >/dev/null 2>&1; then
            EDITOR='vi'
        fi
        [ -n "${EDITOR-}" ] && export EDITOR
    fi
    if [ -z "${VISUAL-}" ] && [ -n "${EDITOR-}" ]; then
        VISUAL="$EDITOR"
        export VISUAL
    fi

    # fzf is installed in devops.yml. These options make it a bordered,
    # bottom-up picker instead of a full-screen list.
    if [ -z "${FZF_DEFAULT_OPTS-}" ] && command -v fzf >/dev/null 2>&1; then
        FZF_DEFAULT_OPTS='--height=60% --layout=reverse --border --info=inline'
        export FZF_DEFAULT_OPTS
    fi

    unset _floatfin_dir _floatfin_brew
    unset -f _floatfin_path_prepend 2>/dev/null || true
fi
