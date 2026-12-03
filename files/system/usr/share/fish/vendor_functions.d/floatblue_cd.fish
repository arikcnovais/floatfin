function floatblue_cd --description 'Change into a directory picked with fzf'
    set -l dir

    if type -q fd
        set dir (fd --type d --hidden --exclude .git 2>/dev/null \
            | fzf --height 40% --reverse --prompt 'cd> ')
    else
        set dir (find . -type d -not -path '*/.git/*' 2>/dev/null \
            | fzf --height 40% --reverse --prompt 'cd> ')
    end

    test -n "$dir"; and cd -- $dir
end
