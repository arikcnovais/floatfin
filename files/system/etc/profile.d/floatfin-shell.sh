# shellcheck shell=sh
# Floatfin aliases and bash initialisation.
#
# zsh and fish have their own files; this one is written so that sourcing it
# from either bash or zsh is harmless.

# Only interactive shells need aliases and key bindings.
case $- in
    *i*) ;;
    *) return 0 ;;
esac

if [ -n "${FLOATFIN_SHELL_LOADED-}" ]; then
    return 0
fi
FLOATFIN_SHELL_LOADED=1
export FLOATFIN_SHELL_LOADED

if [ ! -e "${HOME}/.config/floatfin/no-aliases" ]; then
    alias ls='eza --icons --group-directories-first'
    alias ll='eza -l --icons --group-directories-first --git'
    alias la='eza -la --icons --group-directories-first --git'
    alias lt='eza --tree --level=2 --icons'
    alias cat='bat --paging=never'
    alias grep='rg --color=auto'
    alias df='df -h'
    alias free='free -h'
    alias ip='ip -color=auto'
    alias vi='vim'
    alias ..='cd ..'
    alias ...='cd ../..'
    alias ....='cd ../../..'
fi

# bash-only: zoxide, atuin and fzf key bindings.
if [ -n "${BASH_VERSION-}" ]; then
    if command -v zoxide >/dev/null 2>&1; then
        eval "$(zoxide init bash)"
    fi
    if command -v atuin >/dev/null 2>&1; then
        eval "$(atuin init bash --disable-up-arrow)"
    fi
    if [ -r /usr/share/fzf/shell/key-bindings.bash ]; then
        . /usr/share/fzf/shell/key-bindings.bash
    fi
fi
