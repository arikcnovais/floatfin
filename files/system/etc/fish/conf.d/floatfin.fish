# Floatfin fish integration.
#
# Fish is the login shell Floatfin ships, so this file is the main shell setup:
# the environment bash and zsh get from /etc/profile.d, the shortcuts, the tool
# integrations and the Starship prompt. Fish reads conf.d for every shell, so
# the interactive work is guarded.

set -gx EDITOR nano
set -gx VISUAL nano
set -gx PAGER less
set -gx LESS -R
set -gx MANPAGER 'less -R'
set -gx BAT_THEME ansi
set -gx EZA_ICON_SPACING 2
set -gx FZF_DEFAULT_OPTS '--height 40% --layout=reverse --border=rounded --info=inline'

if status is-interactive
    set -g fish_greeting ""

    # ─── Short names ─────────────────────────────────────────────────────────
    # The same set as bash and zsh. `abbr` expands in place, so the command that
    # runs is visible and still completes.
    if not test -e "$HOME/.config/floatfin/no-aliases"
        abbr --add ls 'eza --icons --group-directories-first'
        abbr --add ll 'eza -l --icons --group-directories-first --git'
        abbr --add la 'eza -la --icons --group-directories-first --git'
        abbr --add lt 'eza --tree --level=2 --icons'
        abbr --add cat 'bat --paging=never'
        abbr --add grep 'rg --color=auto'
        abbr --add df 'df -h'
        abbr --add free 'free -h'
        abbr --add ip 'ip -color=auto'
        abbr --add vi vim
        abbr --add .. 'cd ..'
        abbr --add ... 'cd ../..'
        abbr --add .... 'cd ../../..'

        abbr --add gs 'git status --short --branch'
        abbr --add gd 'git diff'
        abbr --add ga 'git add'
        abbr --add gc 'git commit'
        abbr --add gl 'git log --oneline --graph --decorate -20'
        abbr --add gp 'git pull --rebase'
        abbr --add gP 'git push'
        abbr --add pods 'podman ps --format "table {{.Names}}\t{{.Image}}\t{{.Status}}"'
    end

    # `neofetch` is no longer packaged; keep the command working with the
    # Floatfin card instead of failing.
    if not type -q neofetch; and type -q fastfetch
        function neofetch --description 'Show the Floatfin fastfetch card'
            fastfetch --config /usr/share/floatfin/fastfetch.jsonc $argv
        end
    end

    # ─── History ─────────────────────────────────────────────────────────────
    # Fish already appends, de-duplicates and shares; keep it that way and make
    # the search behave like the other two shells.
    set -g fish_history default
    set -g fish_autosuggestion_enabled 1
    set -g fish_cursor_selection_mode inclusive

    # ─── Tools ───────────────────────────────────────────────────────────────
    if type -q zoxide
        zoxide init fish | source
    end
    if type -q atuin
        atuin init fish --disable-up-arrow | source
    end
    if test -r /usr/share/fzf/shell/key-bindings.fish
        source /usr/share/fzf/shell/key-bindings.fish
    end

    # ─── Prompt ──────────────────────────────────────────────────────────────
    # Starship, in the Floatfin palette. /etc/starship.toml is used unless the
    # user has a config of their own or pointed STARSHIP_CONFIG elsewhere.
    if type -q starship
        if not set -q STARSHIP_CONFIG
            and not test -e "$HOME/.config/starship.toml"
            and test -r /etc/starship.toml
            set -gx STARSHIP_CONFIG /etc/starship.toml
        end
        starship init fish | source
    end

    # ─── Login card ──────────────────────────────────────────────────────────
    if type -q fastfetch; and not test -e "$HOME/.config/floatfin/no-greeting"
        set -l marker_dir "$XDG_RUNTIME_DIR"
        if test -z "$marker_dir"
            set marker_dir /tmp
        end
        set -l marker "$marker_dir/floatfin-greeting-$USER"
        if not test -e "$marker"
            touch "$marker" 2>/dev/null
            fastfetch --config /usr/share/floatfin/fastfetch.jsonc
        end
    end
end
