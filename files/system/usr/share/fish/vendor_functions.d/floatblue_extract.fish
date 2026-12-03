function floatblue_extract --description 'Extract an archive into the current directory'
    if test (count $argv) -ne 1
        printf 'usage: extract <archive>\n' >&2
        return 2
    end
    if not test -f $argv[1]
        printf 'floatblue_extract: no such file: %s\n' $argv[1] >&2
        return 1
    end

    set -l file $argv[1]
    switch $file
        case '*.tar.bz2' '*.tbz2'
            tar -xjf $file
        case '*.tar.gz' '*.tgz'
            tar -xzf $file
        case '*.tar.xz' '*.txz'
            tar -xJf $file
        case '*.tar.zst'
            tar --zstd -xf $file
        case '*.tar'
            tar -xf $file
        case '*.zip'
            unzip -q $file
        case '*.7z'
            7z x $file
        case '*.rar'
            unrar x $file
        case '*.gz'
            gunzip -k $file
        case '*'
            printf 'floatblue_extract: unknown archive type: %s\n' $file >&2
            return 1
    end
end
