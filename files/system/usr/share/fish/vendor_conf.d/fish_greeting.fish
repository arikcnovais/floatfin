function fish_greeting
    # Floatfin login banner: a fastfetch system summary with the fox.txt
    # mascot. The config ships in /usr/share/ublue-os and is shared with the
    # bash/zsh greeting and `float fetch`; the JSON fallback covers a base that
    # only has the plain file. Skipped if a parent shell already greeted this
    # session (UWELCOME_SHOWN is inherited) or the user opted out with
    # ~/.config/no-show-user-motd.
    if test -e ~/.config/no-show-user-motd
        return
    end
    if test -n "$UWELCOME_SHOWN"
        return
    end
    if not set -q UWELCOME_SHOWN
        set -gx UWELCOME_SHOWN 1

        set -l floatfin_banner $FLOATFIN_FASTFETCH_CONFIG
        if not test -r "$floatfin_banner"
            if test -r /usr/share/ublue-os/fastfetch.jsonc
                set floatfin_banner /usr/share/ublue-os/fastfetch.jsonc
            else if test -r /usr/share/ublue-os/fastfetch.json
                set floatfin_banner /usr/share/ublue-os/fastfetch.json
            end
        end

        # `command` so a user alias for fastfetch cannot add a second --config
        # (fastfetch errors with "only one config file can be loaded").
        if type -q fastfetch
            if test -n "$floatfin_banner"; and test -r "$floatfin_banner"
                command fastfetch --config $floatfin_banner
            else
                command fastfetch
            end
        end
        echo '  floatfin tip: type "float" for a guided tour (beginner, workbench or power)'
    end
end
