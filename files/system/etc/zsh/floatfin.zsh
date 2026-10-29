# shellcheck shell=bash
# Floatfin zsh interactive init.
#
# This file is sourced at the top level of /etc/zshrc (the stanza is appended
# by recipes/features/terminal.yml). It cannot live in the profile.d loop:
# Fedora's /etc/zshrc sources every profile.d file inside `emulate -L ksh`,
# which makes zsh plugins and `setopt` misbehave. Environment and aliases come
# from /etc/profile.d/floatfin-env.sh and floatfin-shell.sh; everything zsh
# needs native options for happens here.
#
# Opt out of the alias layer with `float shell aliases off`.

case "$-" in
    *i*) ;;
    *) return 0 2>/dev/null || true ;;
esac

if [ -z "${ZSH_VERSION-}" ]; then
    return 0 2>/dev/null || true
fi

if [ "${_FLOATFIN_ZSH_LOADED-}" = 1 ]; then
    return 0 2>/dev/null || true
fi
_FLOATFIN_ZSH_LOADED=1

# Start from native zsh regardless of what sourced us.
emulate zsh

# --- history ---------------------------------------------------------------
HISTSIZE=50000
SAVEHIST=50000
setopt hist_ignore_dups hist_ignore_space share_history

# --- completion ------------------------------------------------------------
# Fedora's /etc/zshrc only provides pathmunge; without compinit the _float
# completion in site-functions (and every package completion) never loads.
if ! (( $+functions[compdef] )); then
    autoload -Uz compinit
    compinit -C
fi

# --- suggestions and highlighting -----------------------------------------
if [ -r /usr/share/zsh-autosuggestions/zsh-autosuggestions.zsh ]; then
    . /usr/share/zsh-autosuggestions/zsh-autosuggestions.zsh
fi
if [ -r /usr/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh ]; then
    . /usr/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
fi

# --- git diff pager --------------------------------------------------------
if command -v delta >/dev/null 2>&1; then
    GIT_PAGER='delta'
    export GIT_PAGER
fi

# --- prompt ----------------------------------------------------------------
if command -v starship >/dev/null 2>&1 && [ -z "${STARSHIP_SHELL-}" ]; then
    eval "$(starship init zsh)"
fi

# --- zoxide: `cd` learns the directories you actually visit ----------------
# Skip if the base image's zsh config already initialised it.
if command -v zoxide >/dev/null 2>&1 && ! command -v __zoxide_z >/dev/null 2>&1; then
    eval "$(zoxide init zsh --cmd cd)"
fi

# --- atuin: searchable, synced-if-you-want-it history ----------------------
if command -v atuin >/dev/null 2>&1 && ! command -v _atuin_search >/dev/null 2>&1; then
    eval "$(atuin init zsh)"
fi

# --- fzf: Ctrl-R history, Ctrl-T files, Alt-C directories -----------------
if command -v fzf >/dev/null 2>&1 && fzf --zsh >/dev/null 2>&1; then
    eval "$(fzf --zsh)"
fi
