# Floatblue zsh integration.
#
# Sourced from the top level of /etc/zshrc, outside Fedora's `emulate -L ksh`
# profile.d loop, so options and plugins behave normally.
#
# Everything here mirrors the bash and fish setup: the same history behaviour,
# the same shortcuts, the same tools and one Starship prompt.

[[ -o interactive ]] || return 0

if [[ -n "${FLOATBLUE_ZSH_LOADED-}" ]]; then
    return 0
fi
typeset -g FLOATBLUE_ZSH_LOADED=1

# History
HISTFILE="${HISTFILE:-$HOME/.zsh_history}"
HISTSIZE=100000
SAVEHIST=100000
setopt append_history
setopt extended_history
setopt hist_expire_dups_first
setopt hist_find_no_dups
setopt hist_ignore_dups
setopt hist_ignore_space
setopt hist_reduce_blanks
setopt hist_save_no_dups
setopt hist_verify
setopt share_history

# Shell behaviour
setopt autocd
setopt auto_pushd
setopt pushd_ignore_dups
setopt pushd_to_home
setopt extendedglob
setopt interactive_comments
setopt no_beep
setopt prompt_subst

bindkey -e
# Up/Down search the history for what has already been typed, like fish.
bindkey '^[[A' history-search-backward
bindkey '^[[B' history-search-forward
# Home/End work on the line, not just the screen.
bindkey '^[[H' beginning-of-line
bindkey '^[[F' end-of-line

# Completion
autoload -Uz compinit
compinit -i

zstyle ':completion:*' menu select
zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}'
zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}"
zstyle ':completion:*' group-name ''
zstyle ':completion:*:descriptions' format '%F{yellow}-- %d --%f'
zstyle ':completion:*' use-cache on
zstyle ':completion:*' cache-path "${XDG_CACHE_HOME:-$HOME/.cache}/zsh/compcache"
zstyle ':completion:*' squeeze-slashes true
zstyle ':completion:*' completer _expand _complete _correct _approximate
zstyle ':completion:*' ignored-patterns '*.o|*.pyc|__pycache__'

# Short names
if [[ ! -e "${HOME}/.config/floatblue/no-aliases" ]]; then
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

    alias gs='git status --short --branch'
    alias gd='git diff'
    alias ga='git add'
    alias gc='git commit'
    alias gl='git log --oneline --graph --decorate -20'
    alias gp='git pull --rebase'
    alias gP='git push'
    alias pods='podman ps --format "table {{.Names}}\t{{.Image}}\t{{.Status}}"'
fi

# `neofetch` is no longer packaged; keep the command working with the Floatblue
# card instead of failing.
if (( ! $+commands[neofetch] )) && (( $+commands[fastfetch] )); then
    neofetch() { fastfetch --config /usr/share/floatblue/fastfetch.jsonc "$@" }
fi

floatblue_mkcd() {
    if (( $# != 1 )); then
        print -u2 'usage: floatblue_mkcd <directory>'
        return 2
    fi
    mkdir -p -- "$1" && cd -- "$1"
}

floatblue_extract() {
    if (( $# != 1 )); then
        print -u2 'usage: extract <archive>'
        return 2
    fi
    if [[ ! -f "$1" ]]; then
        print -u2 "floatblue_extract: no such file: $1"
        return 1
    fi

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
        *)
            print -u2 "floatblue_extract: unknown archive type: $1"
            return 1
            ;;
    esac
}

# fzf helpers with the same names the fish functions use, so the three shells
# do not disagree about what `floatblue_cd` and `floatblue_edit` mean.
floatblue_cd() {
    local dir

    (( $+commands[fzf] )) || { print -u2 'floatblue_cd: fzf is not installed'; return 1; }

    if (( $+commands[fd] )); then
        dir="$(fd --type d --hidden --exclude .git 2>/dev/null \
            | fzf --height 40% --reverse --prompt 'cd> ')"
    else
        dir="$(find . -type d -not -path '*/.git/*' 2>/dev/null \
            | fzf --height 40% --reverse --prompt 'cd> ')"
    fi

    [[ -n "$dir" ]] && cd -- "$dir"
}

floatblue_edit() {
    local file editor="${EDITOR:-nano}"

    (( $+commands[fzf] )) || { print -u2 'floatblue_edit: fzf is not installed'; return 1; }

    if (( $+commands[fd] )); then
        file="$(fd --type f --hidden --exclude .git 2>/dev/null \
            | fzf --height 40% --reverse --prompt 'edit> ')"
    else
        file="$(find . -type f -not -path '*/.git/*' 2>/dev/null \
            | fzf --height 40% --reverse --prompt 'edit> ')"
    fi

    [[ -n "$file" ]] && sh -c "$editor \"\$1\"" sh "$file"
}

# Plugins
if [ -r /usr/share/zsh-autosuggestions/zsh-autosuggestions.zsh ]; then
    ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE='fg=#64748b'
    ZSH_AUTOSUGGEST_STRATEGY=(history completion)
    ZSH_AUTOSUGGEST_BUFFER_MAX_SIZE=20
    . /usr/share/zsh-autosuggestions/zsh-autosuggestions.zsh
fi
if [ -r /usr/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh ]; then
    # Source first: zsh-syntax-highlighting declares ZSH_HIGHLIGHT_STYLES as an
    # associative array. Assigning to it before that happens turns it into a
    # plain array, and every `ZSH_HIGHLIGHT_STYLES[command]=...` line then fails
    # with "assignment to invalid subscript range" on zsh 5.9.
    . /usr/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
    ZSH_HIGHLIGHT_HIGHLIGHTERS=(main brackets pattern)
    ZSH_HIGHLIGHT_STYLES[command]='fg=#38bdf8,bold'
    ZSH_HIGHLIGHT_STYLES[builtin]='fg=#38bdf8,bold'
    ZSH_HIGHLIGHT_STYLES[alias]='fg=#34d399'
    ZSH_HIGHLIGHT_STYLES[path]='fg=#2dd4bf,underline'
    ZSH_HIGHLIGHT_STYLES[globbing]='fg=#fbbf24'
fi

# Tools
if (( $+commands[zoxide] )); then
    eval "$(zoxide init zsh)"
fi
if (( $+commands[atuin] )); then
    eval "$(atuin init zsh --disable-up-arrow)"
fi
if [ -r /usr/share/fzf/shell/key-bindings.zsh ]; then
    . /usr/share/fzf/shell/key-bindings.zsh
fi

# Prompt
# Starship replaces the hand-written prompt so bash, zsh and fish show the same
# one. The plain prompt stays as the fallback when Starship is missing.
if (( $+commands[starship] )); then
    if [[ -z "${STARSHIP_CONFIG-}" ]] \
        && [[ ! -e "${XDG_CONFIG_HOME:-$HOME/.config}/starship.toml" ]] \
        && [[ -r /etc/starship.toml ]]; then
        typeset -gx STARSHIP_CONFIG=/etc/starship.toml
    fi
    eval "$(starship init zsh)"
else
    PROMPT='%F{cyan}%n%f@%F{blue}%m%f %F{yellow}%~%f %# '
    RPROMPT='%(?..%F{red}%?%f)'
fi
