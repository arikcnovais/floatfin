# Floatfin fish integration.
#
# Fish reads conf.d for every shell, so the interactive work is guarded. The
# greeting uses the same once-per-boot marker as the bash/zsh card.

set -gx EDITOR nano
set -gx VISUAL nano
set -gx PAGER less
set -gx BAT_THEME ansi
set -gx EZA_ICON_SPACING 2

if status is-interactive
    set -g fish_greeting ""

    if not test -e "$HOME/.config/floatfin/no-aliases"
        abbr --add ls 'eza --icons --group-directories-first'
        abbr --add ll 'eza -l --icons --group-directories-first --git'
        abbr --add la 'eza -la --icons --group-directories-first --git'
        abbr --add lt 'eza --tree --level=2 --icons'
        abbr --add cat 'bat --paging=never'
        abbr --add grep 'rg --color=auto'
        abbr --add .. 'cd ..'
        abbr --add ... 'cd ../..'
    end

    if type -q zoxide
        zoxide init fish | source
    end
    if type -q atuin
        atuin init fish --disable-up-arrow | source
    end
    if test -r /usr/share/fzf/shell/key-bindings.fish
        source /usr/share/fzf/shell/key-bindings.fish
    end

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
