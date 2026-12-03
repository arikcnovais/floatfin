function floatblue_edit --description 'Open a file picked with fzf in $EDITOR'
    set -l editor $EDITOR
    test -n "$editor"; or set editor nano

    set -l file
    if type -q fd
        set file (fd --type f --hidden --exclude .git 2>/dev/null \
            | fzf --height 40% --reverse --prompt 'edit> ')
    else
        set file (find . -type f -not -path '*/.git/*' 2>/dev/null \
            | fzf --height 40% --reverse --prompt 'edit> ')
    end

    test -n "$file"; and $editor $file
end
