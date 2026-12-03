# Completions for the floatblue command (wallpaper, theme, appearance, night,
# keyboard, performance and the GTK4 app).

function __floatblue_themes
    for dir in $HOME/.themes /usr/local/share/themes /usr/share/themes
        test -d $dir; or continue
        command ls -1 $dir 2>/dev/null
    end
end

function __floatblue_icons
    for dir in $HOME/.icons /usr/local/share/icons /usr/share/icons
        test -d $dir; or continue
        command ls -1 $dir 2>/dev/null
    end
end

function __floatblue_wallpapers
    set -l dir /usr/share/backgrounds/floatblue
    test -d $dir; or return
    command ls $dir | string match -r '.*\.(png|jpg|jpeg|webp)$'
end

complete -c floatblue -f
complete -c floatblue-material -f

complete -c floatblue -n '__fish_use_subcommand' -a wallpaper -d 'Wallpapers'
complete -c floatblue -n '__fish_use_subcommand' -a theme -d 'The Arc colour, light or dark'
complete -c floatblue -n '__fish_use_subcommand' -a appearance -d 'Theme, icons and light/dark mode'
complete -c floatblue -n '__fish_use_subcommand' -a night -d 'GNOME night light'
complete -c floatblue -n '__fish_use_subcommand' -a keyboard -d 'Keyboard layouts'
complete -c floatblue -n '__fish_use_subcommand' -a performance -d 'Animations and performance mode'
complete -c floatblue -n '__fish_use_subcommand' -a session -d 'Whether a logout is waiting'
complete -c floatblue -n '__fish_use_subcommand' -a extensions -d 'Enable or disable shell extensions'
complete -c floatblue -n '__fish_use_subcommand' -a box -d 'Gentoo, Arch and Funtoo containers'
complete -c floatblue -n '__fish_use_subcommand' -a kits -d 'The modules that build this image'
complete -c floatblue -n '__fish_use_subcommand' -a funtoo -d 'What Funtoo was, and what Floatblue kept'
complete -c floatblue -n '__fish_use_subcommand' -a tune -d 'systemd tuning and boot time'
complete -c floatblue -n '__fish_use_subcommand' -a waydroid -d 'Android apps (Waydroid)'
complete -c floatblue -n '__fish_use_subcommand' -a tour -d 'Open the guided setup again'
complete -c floatblue -n '__fish_use_subcommand' -a notes -d 'Markdown notebook'
complete -c floatblue -n '__fish_use_subcommand' -a calculator -d 'Calculator, history and conversions'
complete -c floatblue -n '__fish_use_subcommand' -a clocks -d 'World clocks, timer and stopwatch'
complete -c floatblue -n '__fish_use_subcommand' -a webapps -d 'Turn a website into an app entry'
complete -c floatblue -n '__fish_use_subcommand' -a doctor -d 'Check the theme and the shell'
complete -c floatblue -n '__fish_use_subcommand' -a diag -d 'Write a read-only support report'
complete -c floatblue -n '__fish_use_subcommand' -a shortcuts -d 'Keyboard shortcuts, paged and searchable'
complete -c floatblue -n '__fish_use_subcommand' -a material -d 'Open the GTK4 appearance app'
complete -c floatblue -n '__fish_use_subcommand' -a centre -d 'Open the Control Centre'
complete -c floatblue -n '__fish_use_subcommand' -a news -d 'What changed in this image'
complete -c floatblue -n '__fish_use_subcommand' -a gdm -d 'Login screen wallpaper'
complete -c floatblue -n '__fish_use_subcommand' -a version -d 'Print the Floatblue release'
complete -c floatblue -n '__fish_use_subcommand' -a help -d 'Show the help'

# wallpaper
complete -c floatblue -n '__fish_seen_subcommand_from wallpaper' -a list -d 'List the shipped wallpapers'
complete -c floatblue -n '__fish_seen_subcommand_from wallpaper' -a current -d 'Print the wallpaper in use'
complete -c floatblue -n '__fish_seen_subcommand_from wallpaper' -a set -d 'Set one by name or path'
complete -c floatblue -n '__fish_seen_subcommand_from wallpaper' -a next -d 'Next wallpaper'
complete -c floatblue -n '__fish_seen_subcommand_from wallpaper' -a random -d 'Random wallpaper'
complete -c floatblue -n '__fish_seen_subcommand_from wallpaper' -a default -d 'Restore the shipped wallpaper'
complete -c floatblue -n '__fish_seen_subcommand_from wallpaper; and __fish_seen_subcommand_from set' \
    -a '(__floatblue_wallpapers)' -d 'Shipped wallpaper'
complete -c floatblue -n '__fish_seen_subcommand_from wallpaper; and __fish_seen_subcommand_from set' \
    -a '(__fish_complete_path)' -d 'Image file'

# theme
complete -c floatblue -n '__fish_seen_subcommand_from theme' -a apply -d 'Apply the chosen colour'
complete -c floatblue -n '__fish_seen_subcommand_from theme' -a color -d 'The colour'
complete -c floatblue -n '__fish_seen_subcommand_from theme' -a shell -d 'The GNOME Shell theme'
complete -c floatblue -n '__fish_seen_subcommand_from theme' -a flatpak -d 'Refresh the theme inside Flatpak sandboxes'
complete -c floatblue -n '__fish_seen_subcommand_from theme; and __fish_seen_subcommand_from shell' \
    -a 'Flat-Remix-Dark Flat-Remix-Light (__floatblue_themes)' -d 'Shell theme'
complete -c floatblue -n '__fish_seen_subcommand_from theme' -a mode -d 'Dark, light or auto'
complete -c floatblue -n '__fish_seen_subcommand_from theme; and __fish_seen_subcommand_from color' \
    -a 'blue cyan green orange red teal violet yellow'
complete -c floatblue -n '__fish_seen_subcommand_from theme; and __fish_seen_subcommand_from mode' \
    -a 'dark light auto toggle'

# box
complete -c floatblue -n '__fish_seen_subcommand_from box' -a list -d 'The boxes and their state'
complete -c floatblue -n '__fish_seen_subcommand_from box' -a arch -d 'Arch, with pacman, paru and yay'
complete -c floatblue -n '__fish_seen_subcommand_from box' -a gentoo -d 'Gentoo, with emerge'
complete -c floatblue -n '__fish_seen_subcommand_from box' -a funtoo -d 'Funtoo tooling on a Gentoo tree (ego, epro)'
complete -c floatblue -n '__fish_seen_subcommand_from box' -a enter -d 'Open a shell in a box'
complete -c floatblue -n '__fish_seen_subcommand_from box' -a remove -d 'Delete a box'
complete -c floatblue -n '__fish_seen_subcommand_from box; and __fish_seen_subcommand_from enter remove' \
    -a 'arch gentoo funtoo'

# kits
complete -c floatblue -n '__fish_seen_subcommand_from kits' -a list -d 'The modules, in build order'
complete -c floatblue -n '__fish_seen_subcommand_from kits' \
    -a '(cut -f1 /usr/share/floatblue/kits.tsv 2>/dev/null | grep -v "^#")' -d 'Kit'

# tune
complete -c floatblue -n '__fish_seen_subcommand_from tune' -a status -d 'What is in effect now'
complete -c floatblue -n '__fish_seen_subcommand_from tune' -a slow -d 'Slowest units and the critical chain'
complete -c floatblue -n '__fish_seen_subcommand_from tune' -a reset -d 'Remove the journal cap'

# appearance
complete -c floatblue -n '__fish_seen_subcommand_from appearance' -a show -d 'What is in use'
complete -c floatblue -n '__fish_seen_subcommand_from appearance' -a mode -d 'Light, dark or toggle'
complete -c floatblue -n '__fish_seen_subcommand_from appearance' -a theme -d 'GTK theme'
complete -c floatblue -n '__fish_seen_subcommand_from appearance' -a icons -d 'Icon theme'
complete -c floatblue -n '__fish_seen_subcommand_from appearance' -a reset -d 'Image defaults'
complete -c floatblue -n '__fish_seen_subcommand_from appearance' -a layout -d 'Desktop layout: gnome, macos, windows, android'
complete -c floatblue -n '__fish_seen_subcommand_from appearance; and __fish_seen_subcommand_from layout' \
    -a 'gnome macos windows android reset'
complete -c floatblue -n '__fish_seen_subcommand_from appearance; and __fish_seen_subcommand_from theme; and __fish_seen_subcommand_from set' \
    -a '(__floatblue_themes)' -d 'GTK theme'
complete -c floatblue -n '__fish_seen_subcommand_from appearance; and __fish_seen_subcommand_from icons; and __fish_seen_subcommand_from set' \
    -a '(__floatblue_icons)' -d 'Icon theme'

# night
complete -c floatblue -n '__fish_seen_subcommand_from night' -a on -d 'Turn the night light on'
complete -c floatblue -n '__fish_seen_subcommand_from night' -a off -d 'Turn the night light off'
complete -c floatblue -n '__fish_seen_subcommand_from night' -a toggle -d 'Toggle the night light'
complete -c floatblue -n '__fish_seen_subcommand_from night' -a set -d 'Temperature in kelvin'
complete -c floatblue -n '__fish_seen_subcommand_from night' -a show -d 'Settings'

# keyboard
complete -c floatblue -n '__fish_seen_subcommand_from keyboard' -a show -d 'Layouts in use'
complete -c floatblue -n '__fish_seen_subcommand_from keyboard' -a list -d 'Layouts this system knows'
complete -c floatblue -n '__fish_seen_subcommand_from keyboard' -a set -d 'Set one layout'
complete -c floatblue -n '__fish_seen_subcommand_from keyboard' -a reset -d 'System default'
complete -c floatblue -n '__fish_seen_subcommand_from keyboard; and __fish_seen_subcommand_from set' \
    -a '(localectl list-x11-keymap-layouts 2>/dev/null)' -d 'Layout'

# gdm
complete -c floatblue -n '__fish_seen_subcommand_from gdm' -a apply -d 'Use your wallpaper on the login screen'
complete -c floatblue -n '__fish_seen_subcommand_from gdm' -a status -d 'What the login screen uses'
complete -c floatblue -n '__fish_seen_subcommand_from gdm' -a reset -d 'Image default'

# performance
complete -c floatblue -n '__fish_seen_subcommand_from performance' -a on -d 'Animations off'
complete -c floatblue -n '__fish_seen_subcommand_from performance' -a off -d 'Animations on'
complete -c floatblue -n '__fish_seen_subcommand_from performance' -a status -d 'Current state'

# session
complete -c floatblue -n '__fish_seen_subcommand_from session' -a status -d 'Say whether a logout is waiting'
complete -c floatblue -n '__fish_seen_subcommand_from session' -a reload -d 'Ask the shell to reload the theme'
complete -c floatblue -n '__fish_seen_subcommand_from session' -a logout -d 'Log out now'

# extensions
complete -c floatblue -n '__fish_seen_subcommand_from extensions' -a list -d 'List the recommended extensions'
complete -c floatblue -n '__fish_seen_subcommand_from extensions' -a enable -d 'Enable an extension'
complete -c floatblue -n '__fish_seen_subcommand_from extensions' -a disable -d 'Disable an extension'
complete -c floatblue -n '__fish_seen_subcommand_from extensions' -a toggle -d 'Toggle an extension'
complete -c floatblue -n '__fish_seen_subcommand_from extensions' \
    -a 'user-theme dash-to-dock appindicator caffeine just-perfection' -d 'Extension'

# waydroid
complete -c floatblue -n '__fish_seen_subcommand_from waydroid' -a status -d 'Android support and firewall state'
complete -c floatblue -n '__fish_seen_subcommand_from waydroid' -a setup -d 'Guided setup and image download'
complete -c floatblue -n '__fish_seen_subcommand_from waydroid' -a start -d 'Start the Android session'
complete -c floatblue -n '__fish_seen_subcommand_from waydroid' -a stop -d 'Stop the Android session'
complete -c floatblue -n '__fish_seen_subcommand_from waydroid' -a ui -d 'Open the Android window'
complete -c floatblue -n '__fish_seen_subcommand_from waydroid' -a diagnose -d 'The same checks as floatblue doctor'

# diag and shortcuts
complete -c floatblue -n '__fish_seen_subcommand_from diag report support' -l stdout -s s -d 'Print the report instead of writing a file'
complete -c floatblue -n '__fish_seen_subcommand_from diag report support' -l output -s o -r -d 'Write the report to this file'
complete -c floatblue -n '__fish_seen_subcommand_from diag report support' -l help -s h -d 'Show the help'
complete -c floatblue -n '__fish_seen_subcommand_from keybinds shortcuts keys shortcut' -l search -s s -r -d 'Only lines that mention this word'
complete -c floatblue -n '__fish_seen_subcommand_from keybinds shortcuts keys shortcut' -l help -s h -d 'Show the help'
