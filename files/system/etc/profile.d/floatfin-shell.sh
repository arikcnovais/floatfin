# shellcheck shell=bash
# Floatfin interactive shell layer — bash and zsh.
#
# Fish gets the same features from /etc/fish/conf.d/floatfin.fish. Everything
# here is additive and guarded: if a tool is missing, its aliases are not
# created, so a stripped channel never leaves a command that cannot run.
#
# Turn the alias layer off for one user with:
#   float shell aliases off        (or touch ~/.config/floatfin/no-aliases)
# Turn it back on with `float shell aliases on`.
#
# The file is written for both shells; each block picks the syntax it needs.

case "$-" in
    *i*) ;;
    *) return 0 2>/dev/null || true ;;
esac

# Not exported: every new interactive shell should initialise its own prompt,
# zoxide hook and history, while the guard still keeps a login shell that also
# sources /etc/bashrc from doing it twice.
if [ "${FLOATFIN_SHELL_LOADED-}" = 1 ]; then
    return 0 2>/dev/null || true
fi
FLOATFIN_SHELL_LOADED=1

if [ -n "${BASH_VERSION-}" ]; then
    _floatfin_shell=bash
elif [ -n "${ZSH_VERSION-}" ]; then
    _floatfin_shell=zsh
else
    return 0 2>/dev/null || true
fi

# --- bash: history that survives closing the window ------------------------
# zsh's history options, completion and plugins cannot run here: Fedora's
# /etc/zshrc sources profile.d inside `emulate -L ksh`, which breaks zsh
# plugins. /etc/profile.d/floatfin-zsh.sh is sourced from /etc/zshrc directly
# (terminal.yml appends the stanza) and owns everything zsh-specific.
if [ "$_floatfin_shell" = bash ]; then
    HISTSIZE=50000
    HISTFILESIZE=50000
    HISTCONTROL=ignoreboth
    shopt -s histappend checkwinsize 2>/dev/null || true
fi

no_aliases=0
[ -n "${FLOATFIN_NO_ALIASES-}" ] && no_aliases=1
[ -f "${XDG_CONFIG_HOME:-${HOME}/.config}/floatfin/no-aliases" ] && no_aliases=1

if [ "$no_aliases" = 0 ]; then
    # --- listing and navigation, when the modern tool is installed ---------
    if command -v eza >/dev/null 2>&1; then
        alias ls='eza --icons=auto'
        alias ll='eza -la --icons=auto'
        alias lt='eza --tree'
    fi
    command -v bat >/dev/null 2>&1 && alias cat='bat'
    command -v rg >/dev/null 2>&1 && alias grep='rg'
    command -v btop >/dev/null 2>&1 && alias top='btop'
    command -v duf >/dev/null 2>&1 && alias df='duf'
    command -v fd >/dev/null 2>&1 && alias find='fd'
    command -v du >/dev/null 2>&1 && command -v dust >/dev/null 2>&1 && alias du='dust'
    command -v procs >/dev/null 2>&1 && alias ps='procs'
    command -v difft >/dev/null 2>&1 && alias diff='difft'
    command -v hexyl >/dev/null 2>&1 && alias hex='hexyl'
    command -v glow >/dev/null 2>&1 && alias md='glow'
    command -v uutils-coreutils >/dev/null 2>&1 && alias uu='uutils-coreutils'
    alias free='free -h'
    alias ping='ping -c 4'
    alias mkdir='mkdir -p'

    # --- git --------------------------------------------------------------
    alias gst='git status'
    alias ga='git add -A'
    alias gc='git commit -m'
    alias gcam='git add -A && git commit -m'
    alias gl='git log --oneline --graph --decorate -20'

    # --- day-2 ------------------------------------------------------------
    alias update='sudo bootc upgrade'
    alias up='bootc status | head'
    alias db='distrobox'
    alias dbe='distrobox enter'
    alias brewi='brew install'
    alias brewl='brew list --formula'
fi

# Aliases are all zsh needs from this file; the zsh init file sets up the
# prompt, completion and plugins with native options.
if [ "$_floatfin_shell" = zsh ]; then
    unset no_aliases _floatfin_shell
    return 0 2>/dev/null || true
fi

# --- git diff pager --------------------------------------------------------
if command -v delta >/dev/null 2>&1; then
    GIT_PAGER='delta'
    export GIT_PAGER
fi

# --- prompt ----------------------------------------------------------------
# `STARSHIP_SHELL` is set by starship's own init, so the base image's bashrc
# and this file cannot both install the prompt.
if command -v starship >/dev/null 2>&1 && [ -z "${STARSHIP_SHELL-}" ]; then
    eval "$(starship init "$_floatfin_shell")"
fi

# --- zoxide: `cd` learns the directories you actually visit ----------------
# The function guard avoids initialising twice when the base image's own
# bashrc already loaded zoxide.
if command -v zoxide >/dev/null 2>&1 && ! command -v __zoxide_z >/dev/null 2>&1; then
    eval "$(zoxide init "$_floatfin_shell" --cmd cd)"
fi

# --- atuin: searchable, synced-if-you-want-it history ----------------------
if command -v atuin >/dev/null 2>&1 && ! command -v __atuin_history >/dev/null 2>&1; then
    eval "$(atuin init "$_floatfin_shell")"
fi

# --- fzf: Ctrl-R history, Ctrl-T files, Alt-C directories -----------------
if command -v fzf >/dev/null 2>&1; then
    if [ "$_floatfin_shell" = bash ] && fzf --bash >/dev/null 2>&1; then
        eval "$(fzf --bash)"
    elif [ "$_floatfin_shell" = zsh ] && fzf --zsh >/dev/null 2>&1; then
        eval "$(fzf --zsh)"
    fi
fi

unset no_aliases _floatfin_shell
