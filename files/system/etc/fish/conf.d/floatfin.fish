# Floatfin terminal defaults (fish).
#
# The fish half of the shell integration. bash and zsh get the same features
# from /etc/profile.d/floatfin-env.sh and /etc/profile.d/floatfin-shell.sh, and
# all three shells honour the same per-user opt-outs:
#
#   ~/.config/floatfin/no-aliases   skip the alias layer
#   ~/.config/no-show-user-motd     skip the login greeting
#
# Aliases are only created when the tool exists, so a stripped channel never
# leaves a command that cannot run.

# Prompt: starship when present, else a clean fallback.
function __floatfin_config_home
    if set -q XDG_CONFIG_HOME; and test -n "$XDG_CONFIG_HOME"
        echo $XDG_CONFIG_HOME
    else
        echo ~/.config
    end
end

if command -q starship
    set -l floatfin_config (__floatfin_config_home)
    if not test -f "$floatfin_config/starship.toml"
        set -gx STARSHIP_CONFIG /etc/starship.toml
    end
    starship init fish | source
else
    function fish_prompt
        printf '%s › ' (prompt_pwd)
    end
end

# --- aliases ---------------------------------------------------------------
function __floatfin_aliases_enabled
    if set -q FLOATFIN_NO_ALIASES
        return 1
    end
    set -l floatfin_config (__floatfin_config_home)
    if test -f "$floatfin_config/floatfin/no-aliases"
        return 1
    end
    return 0
end

if __floatfin_aliases_enabled
    # --- navigation & listing (terminal-first, keyboard-light) ------------
    if command -q eza
        alias ls 'eza --icons=auto'
        alias ll 'eza -la --icons=auto'
        alias lt 'eza --tree'
    end
    command -q bat; and alias cat 'bat'
    command -q rg; and alias grep 'rg'
    command -q btop; and alias top 'btop'
    command -q duf; and alias df 'duf'
    command -q fd; and alias find 'fd'
    command -q dust; and alias du 'dust'
    command -q procs; and alias ps 'procs'
    command -q difft; and alias diff 'difft'
    command -q hexyl; and alias hex 'hexyl'
    command -q glow; and alias md 'glow'
    command -q uutils-coreutils; and alias uu 'uutils-coreutils'
    alias free 'free -h'
    alias ping 'ping -c 4'
    alias mkdir 'mkdir -p'

    # --- git ---------------------------------------------------------------
    alias gst 'git status'
    alias ga 'git add -A'
    alias gc 'git commit -m'
    alias gcam 'git add -A && git commit -m'
    alias gl 'git log --oneline --graph --decorate -20'

    # --- system shortcuts --------------------------------------------------
    # No `status` alias: it is a reserved fish keyword, and `alias status ...`
    # fails at startup with "cannot use reserved keyword as function name".
    # Use `bootc status`, `sudo bootc status`, or `float status` instead.
    alias update 'sudo bootc upgrade'
    alias up 'bootc status | head'
    # No `fastfetch` alias either: wrapping the binary would also capture the
    # login banner's `fastfetch --config ...` call and pass the flag twice.

    # --- toolbox & packages ------------------------------------------------
    alias db 'distrobox'
    alias dbe 'distrobox enter'
    alias brewi 'brew install'
    alias brewl 'brew list --formula'
end

# --- git diff pager --------------------------------------------------------
if command -q delta
    set -gx GIT_PAGER delta
end

# --- history ---------------------------------------------------------------
# atuin gives searchable shell history; the up-arrow becomes a fuzzy search.
# The function guard avoids a second init when the base image already did it.
if command -q atuin
    if not functions -q _atuin_search
        atuin init fish | source
    end
    if __floatfin_aliases_enabled
        alias hist 'atuin search'
    end
end

# --- zoxide: jump anywhere you've already been -----------------------------
if command -q zoxide
    if not functions -q __zoxide_z
        zoxide init fish | source
    end
    if __floatfin_aliases_enabled
        alias cd 'z'
        alias zi 'z -i'
    end
end

# --- fzf: Ctrl-R history, Ctrl-T files, Alt-C directories -----------------
if command -q fzf
    fzf --fish 2>/dev/null | source
end
