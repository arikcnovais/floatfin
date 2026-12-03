# shellcheck shell=sh
# Floatblue aliases, history and bash initialisation.
#
# zsh and fish have their own files; this one is written so that sourcing it
# from bash or zsh is harmless, and so that a partially configured system still
# gets a usable shell instead of an error.

# Only interactive shells need aliases, key bindings and a prompt.
case $- in
    *i*) ;;
    *) return 0 ;;
esac

if [ -n "${FLOATBLUE_SHELL_LOADED-}" ]; then
    return 0
fi
FLOATBLUE_SHELL_LOADED=1
export FLOATBLUE_SHELL_LOADED

# History
# A shared, de-duplicated history is what zsh and fish already give out of the
# box, so bash gets the same: appended instead of overwritten, duplicates
# removed, no leading-space commands, and timestamps in `history`.

HISTSIZE=100000
HISTFILESIZE=200000
HISTCONTROL=ignoreboth:erasedups
HISTIGNORE='ls:ll:la:lt:cd:bg:fg:clear:exit:history'
HISTTIMEFORMAT='%F %T '
export HISTSIZE HISTFILESIZE HISTCONTROL HISTIGNORE HISTTIMEFORMAT

if [ -n "${BASH_VERSION-}" ]; then
    # Bash-only; zsh sources this file too, which is why it is guarded.
    # shellcheck disable=SC3044
    shopt -s histappend checkwinsize cdspell dirspell
    # Completion that ignores case and lists ambiguous matches at once.
    bind 'set completion-ignore-case on' 2>/dev/null || true
    bind 'set show-all-if-ambiguous on' 2>/dev/null || true
    # Up/Down search the history for the current prefix, like fish. atuin is
    # set up with --disable-up-arrow so it does not take these keys back.
    bind '"\e[A": history-search-backward' 2>/dev/null || true
    bind '"\e[B": history-search-forward' 2>/dev/null || true
fi

# Short names

if [ ! -e "${HOME}/.config/floatblue/no-aliases" ]; then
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

    # Git and container shortcuts, the same ones fish and zsh define.
    alias gs='git status --short --branch'
    alias gd='git diff'
    alias ga='git add'
    alias gc='git commit'
    alias gl='git log --oneline --graph --decorate -20'
    alias gp='git pull --rebase'
    alias gP='git push'
    alias pods='podman ps --format "table {{.Names}}\t{{.Image}}\t{{.Status}}"'
fi

# `neofetch` was the old name for this card and is no longer packaged, so the
# command still works and still shows the Floatblue config, not a bare system
# report or a "command not found".
if ! command -v neofetch >/dev/null 2>&1 && command -v fastfetch >/dev/null 2>&1; then
    neofetch() { fastfetch --config /usr/share/floatblue/fastfetch.jsonc "$@"; }
fi

# Small functions

floatblue_mkcd() {
    [ $# -eq 1 ] || { printf 'usage: floatblue_mkcd <directory>\n' >&2; return 2; }
    mkdir -p -- "$1" && cd -- "$1" || return 1
}

floatblue_extract() {
    [ $# -eq 1 ] || { printf 'usage: extract <archive>\n' >&2; return 2; }
    [ -f "$1" ] || { printf 'floatblue_extract: no such file: %s\n' "$1" >&2; return 1; }

    case "$1" in
        *.tar.bz2 | *.tbz2) tar -xjf "$1" ;;
        *.tar.gz | *.tgz) tar -xzf "$1" ;;
        *.tar.xz | *.txz) tar -xJf "$1" ;;
        *.tar.zst) tar --zstd -xf "$1" ;;
        *.tar) tar -xf "$1" ;;
        *.zip) unzip -q "$1" ;;
        *.7z) 7z x "$1" ;;
        *.rar) unrar x "$1" ;;
        *.gz) gunzip -k "$1" ;;
        *) printf 'floatblue_extract: unknown archive type: %s\n' "$1" >&2; return 1 ;;
    esac
}

# fzf helpers, the same two the fish functions provide. They are guarded so a
# shell without fzf still behaves normally instead of printing "command not
# found" on a keypress.
floatblue_cd() {
    _floatblue_dir=

    command -v fzf >/dev/null 2>&1 \
        || { printf 'floatblue_cd: fzf is not installed\n' >&2; return 1; }

    if command -v fd >/dev/null 2>&1; then
        _floatblue_dir="$(fd --type d --hidden --exclude .git 2>/dev/null \
            | fzf --height 40% --reverse --prompt 'cd> ')"
    else
        _floatblue_dir="$(find . -type d -not -path '*/.git/*' 2>/dev/null \
            | fzf --height 40% --reverse --prompt 'cd> ')"
    fi

    # No `local` here: this file is sourced by bash, zsh and a POSIX shell, and
    # an emptied prefixed variable keeps fzf's variables out of the user's.
    if [ -z "$_floatblue_dir" ]; then
        unset _floatblue_dir
        return 1
    fi

    cd -- "$_floatblue_dir" || { unset _floatblue_dir; return 1; }
    unset _floatblue_dir
}

floatblue_edit() {
    _floatblue_editor="${EDITOR:-nano}"
    _floatblue_file=

    command -v fzf >/dev/null 2>&1 \
        || { printf 'floatblue_edit: fzf is not installed\n' >&2; return 1; }

    if command -v fd >/dev/null 2>&1; then
        _floatblue_file="$(fd --type f --hidden --exclude .git 2>/dev/null \
            | fzf --height 40% --reverse --prompt 'edit> ')"
    else
        _floatblue_file="$(find . -type f -not -path '*/.git/*' 2>/dev/null \
            | fzf --height 40% --reverse --prompt 'edit> ')"
    fi

    if [ -z "$_floatblue_file" ]; then
        unset _floatblue_editor _floatblue_file
        return 1
    fi

    sh -c "$_floatblue_editor \"\$1\"" sh "$_floatblue_file"
    unset _floatblue_editor _floatblue_file
}

# Tools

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

# Prompt
# Starship reads /etc/starship.toml unless the user wrote a config of their own
# or pointed STARSHIP_CONFIG somewhere else.

if command -v starship >/dev/null 2>&1; then
    if [ -z "${STARSHIP_CONFIG-}" ] \
        && [ ! -e "${XDG_CONFIG_HOME:-$HOME/.config}/starship.toml" ] \
        && [ -r /etc/starship.toml ]; then
        STARSHIP_CONFIG=/etc/starship.toml
        export STARSHIP_CONFIG
    fi
    if [ -n "${BASH_VERSION-}" ]; then
        eval "$(starship init bash)"
    fi
fi
