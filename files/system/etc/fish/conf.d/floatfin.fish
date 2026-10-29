# Floatfin terminal defaults (fish).
# Prompt via starship when present, else a clean fallback. Aliases glue the
# baked-in CLI tools (eza, bat, rg, btop, dust, procs, difft, hexyl) to
# familiar names.

if command -q starship
    starship init fish | source
else
    function fish_prompt
        printf '%s › ' (prompt_pwd)
    end
end

# --- navigation & listing (terminal-first, keyboard-light) ----------------
alias ls 'eza --icons=auto'
alias ll 'eza -la --icons=auto'
alias lt 'eza --tree'
alias cat 'bat'
alias grep 'rg'
alias top 'btop'
alias df 'duf'
alias find 'fd'
alias free 'free -h'
alias ping 'ping -c 4'
alias mkdir 'mkdir -p'

# --- Rust drop-in replacements ---------------------------------------------
# uutils-coreutils is a multicall binary; `uu ls`, `uu cp`, `uu sha256sum`...
# GNU coreutils stays installed, so scripts and recovery shells are untouched.
alias uu 'uutils-coreutils'
alias ps 'procs'
alias du 'dust'
alias diff 'difft'
alias hex 'hexyl'
alias md 'glow'

# --- git -------------------------------------------------------------------
alias gst 'git status'
alias ga 'git add -A'
alias gc 'git commit -m'
alias gcam 'git add -A && git commit -m'
alias gl 'git log --oneline --graph --decorate -20'

# delta makes git diffs readable; only opt in when it is actually present.
if command -q delta
    set -gx GIT_PAGER delta
end
# atuin gives searchable shell history; the up-arrow becomes a fuzzy search.
if command -q atuin
    atuin init fish | source
    alias hist 'atuin search'
end

# --- system shortcuts ------------------------------------------------------
# No `status` alias: it is a reserved fish keyword, and `alias status ...`
# fails at startup with "cannot use reserved keyword as function name".
# Use `bootc status`, `sudo bootc status`, or `float status` instead.
alias update 'sudo bootc upgrade'
alias up 'bootc status | head'
# No `fastfetch` alias either: wrapping the binary would also capture the
# login banner's `fastfetch --config ...` call and pass the flag twice.
# Plain `fastfetch` still shows the stock layout; the otter banner is the
# greeting, and `float` has a fastfetch panel.

# --- toolbox & packages ----------------------------------------------------
alias db 'distrobox'
alias dbe 'distrobox enter'
alias brewi 'brew install'
alias brewl 'brew list --formula'

# --- zoxide: jump anywhere you've already been -----------------------------
if command -q zoxide
    zoxide init fish | source
    alias cd 'z'
    alias zi 'z -i'
end
