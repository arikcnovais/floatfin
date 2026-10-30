# Completions for the floatfin command (wallpaper, keyboard and sway).

function __floatfin_wallpapers
    set -l dir /usr/share/backgrounds/floatfin
    test -d $dir; or return
    command ls $dir | string match -r '.*\.(png|jpg|jpeg|webp)$'
end

function __floatfin_layouts
    printf '%s\n' abnt2 us us-intl es es-latam pt gb fr de it jp ru
end

complete -c floatfin -f

complete -c floatfin -n '__fish_use_subcommand' -a wallpaper -d 'Wallpapers'
complete -c floatfin -n '__fish_use_subcommand' -a keyboard -d 'Keyboard layouts'
complete -c floatfin -n '__fish_use_subcommand' -a night -d 'Night light (gammastep)'
complete -c floatfin -n '__fish_use_subcommand' -a tweaks -d 'The settings menu'
complete -c floatfin -n '__fish_use_subcommand' -a sway -d 'Sway settings'
complete -c floatfin -n '__fish_use_subcommand' -a version -d 'Print the Floatfin release'
complete -c floatfin -n '__fish_use_subcommand' -a help -d 'Show the help'

# wallpaper
complete -c floatfin -n '__fish_seen_subcommand_from wallpaper' -a list -d 'List the shipped wallpapers'
complete -c floatfin -n '__fish_seen_subcommand_from wallpaper' -a current -d 'Print the wallpaper in use'
complete -c floatfin -n '__fish_seen_subcommand_from wallpaper' -a set -d 'Set one by name or path'
complete -c floatfin -n '__fish_seen_subcommand_from wallpaper' -a next -d 'Next wallpaper'
complete -c floatfin -n '__fish_seen_subcommand_from wallpaper' -a random -d 'Random wallpaper'
complete -c floatfin -n '__fish_seen_subcommand_from wallpaper' -a pick -d 'Pick a folder, then an image'
complete -c floatfin -n '__fish_seen_subcommand_from wallpaper' -a pictures -d 'Pick from the pictures folder'
complete -c floatfin -n '__fish_seen_subcommand_from wallpaper' -a desktop -d 'Pick from the desktop folder'
complete -c floatfin -n '__fish_seen_subcommand_from wallpaper' -a default -d 'Restore the default wallpaper'
complete -c floatfin -n '__fish_seen_subcommand_from wallpaper' -a restore -d 'Reapply the saved wallpaper'
complete -c floatfin -n '__fish_seen_subcommand_from wallpaper; and __fish_seen_subcommand_from set' \
    -a '(__floatfin_wallpapers)' -d 'Shipped wallpaper'
complete -c floatfin -n '__fish_seen_subcommand_from wallpaper; and __fish_seen_subcommand_from set' \
    -a '(__fish_complete_path)' -d 'Image file'
complete -c floatfin -n '__fish_seen_subcommand_from wallpaper; and __fish_seen_subcommand_from pick pictures desktop' \
    -a '(__fish_complete_directories)' -d 'Folder'

# keyboard
complete -c floatfin -n '__fish_seen_subcommand_from keyboard' -a show -d 'Current layout and saved settings'
complete -c floatfin -n '__fish_seen_subcommand_from keyboard' -a list -d 'Layouts this system knows'
complete -c floatfin -n '__fish_seen_subcommand_from keyboard' -a set -d 'Switch layout'
complete -c floatfin -n '__fish_seen_subcommand_from keyboard' -a toggle -d 'Cycle to the next layout'
complete -c floatfin -n '__fish_seen_subcommand_from keyboard' -a swap -d 'Exchange primary and second layout'
complete -c floatfin -n '__fish_seen_subcommand_from keyboard' -a options -d 'Extra xkb options'
complete -c floatfin -n '__fish_seen_subcommand_from keyboard' -a reset -d 'Drop the override'
complete -c floatfin -n '__fish_seen_subcommand_from keyboard; and __fish_seen_subcommand_from set swap' \
    -a '(__floatfin_layouts)' -d 'Layout'
complete -c floatfin -n '__fish_seen_subcommand_from keyboard; and __fish_seen_subcommand_from set' \
    -l also -r -a '(__floatfin_layouts)' -d 'Second layout'
complete -c floatfin -n '__fish_seen_subcommand_from keyboard; and __fish_seen_subcommand_from set' \
    -l options -r -a 'grp:alt_shift_toggle grp:win_space_toggle' -d 'xkb options'
complete -c floatfin -n '__fish_seen_subcommand_from keyboard; and __fish_seen_subcommand_from set' \
    -l solo -d 'Drop the second layout'
complete -c floatfin -n '__fish_seen_subcommand_from keyboard; and __fish_seen_subcommand_from set' \
    -l system -d 'Change console and login screen too'

# night
complete -c floatfin -n '__fish_seen_subcommand_from night' -a show -d 'Settings and whether it is running'
complete -c floatfin -n '__fish_seen_subcommand_from night' -a on -d 'Turn the night light on'
complete -c floatfin -n '__fish_seen_subcommand_from night' -a off -d 'Turn the night light off'
complete -c floatfin -n '__fish_seen_subcommand_from night' -a toggle -d 'Toggle the night light'
complete -c floatfin -n '__fish_seen_subcommand_from night' -a set -d 'Night temperature in kelvin'
complete -c floatfin -n '__fish_seen_subcommand_from night' -a warmer -d '500K warmer'
complete -c floatfin -n '__fish_seen_subcommand_from night' -a cooler -d '500K cooler'
complete -c floatfin -n '__fish_seen_subcommand_from night' -a schedule -d 'Follow the sun at a position'
complete -c floatfin -n '__fish_seen_subcommand_from night' -a reset -d 'Forget the settings'

# sway
complete -c floatfin -n '__fish_seen_subcommand_from sway' -a show -d 'Every setting and its value'
complete -c floatfin -n '__fish_seen_subcommand_from sway' -a layout -d 'Layout of the focused container'
complete -c floatfin -n '__fish_seen_subcommand_from sway' -a gaps -d 'Gaps preset'
complete -c floatfin -n '__fish_seen_subcommand_from sway' -a borders -d 'Border width'
complete -c floatfin -n '__fish_seen_subcommand_from sway' -a toggle -d 'Toggle smart gaps, borders or focus-follows-mouse'
complete -c floatfin -n '__fish_seen_subcommand_from sway' -a bar -d 'Bar position and visibility'
complete -c floatfin -n '__fish_seen_subcommand_from sway' -a dock -d 'Dock behaviour'
complete -c floatfin -n '__fish_seen_subcommand_from sway' -a doctor -d 'Check the session and the config'
complete -c floatfin -n '__fish_seen_subcommand_from sway' -a reset -d 'Remove the overrides'
complete -c floatfin -n '__fish_seen_subcommand_from sway' -a menu -d 'The settings menu'
complete -c floatfin -n '__fish_seen_subcommand_from sway; and __fish_seen_subcommand_from layout' \
    -a 'tile splitv tabbed stacking cycle'
complete -c floatfin -n '__fish_seen_subcommand_from sway; and __fish_seen_subcommand_from gaps' \
    -a 'off compact default roomy'
complete -c floatfin -n '__fish_seen_subcommand_from sway; and __fish_seen_subcommand_from borders' \
    -a 'none thin normal'
complete -c floatfin -n '__fish_seen_subcommand_from sway; and __fish_seen_subcommand_from bar' \
    -a 'top bottom show hide toggle'
complete -c floatfin -n '__fish_seen_subcommand_from sway; and __fish_seen_subcommand_from dock' \
    -a 'autohide always toggle'
