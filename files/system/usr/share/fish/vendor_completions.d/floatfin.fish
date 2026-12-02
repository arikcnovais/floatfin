# Completions for the floatfin command (wallpaper, theme, appearance, night,
# keyboard, performance and the GTK4 app).

function __floatfin_presets
    set -l dirs $HOME/.themes/Material-Gnome/themes /usr/share/themes/Material-Gnome/themes
    for dir in $dirs
        test -d $dir; or continue
        command ls -1 $dir 2>/dev/null | string replace -r '\.json$' ''
    end
end

function __floatfin_layouts
    set -l dirs $HOME/.themes/Material-Gnome/gnome-shell/layouts /usr/share/themes/Material-Gnome/gnome-shell/layouts
    for dir in $dirs
        test -d $dir; or continue
        command ls -1 $dir 2>/dev/null | string replace -r '\.css$' '' | string match -v active-layout
    end
end

function __floatfin_themes
    for dir in $HOME/.themes /usr/local/share/themes /usr/share/themes
        test -d $dir; or continue
        command ls -1 $dir 2>/dev/null
    end
end

function __floatfin_icons
    for dir in $HOME/.icons /usr/local/share/icons /usr/share/icons
        test -d $dir; or continue
        command ls -1 $dir 2>/dev/null
    end
end

function __floatfin_wallpapers
    set -l dir /usr/share/backgrounds/floatfin
    test -d $dir; or return
    command ls $dir | string match -r '.*\.(png|jpg|jpeg|webp)$'
end

complete -c floatfin -f
complete -c floatfin-material -f

complete -c floatfin -n '__fish_use_subcommand' -a wallpaper -d 'Wallpapers'
complete -c floatfin -n '__fish_use_subcommand' -a theme -d 'Material You colours (matugen)'
complete -c floatfin -n '__fish_use_subcommand' -a appearance -d 'Theme, icons and light/dark mode'
complete -c floatfin -n '__fish_use_subcommand' -a night -d 'GNOME night light'
complete -c floatfin -n '__fish_use_subcommand' -a keyboard -d 'Keyboard layouts'
complete -c floatfin -n '__fish_use_subcommand' -a performance -d 'Animations and performance mode'
complete -c floatfin -n '__fish_use_subcommand' -a session -d 'Whether a logout is waiting'
complete -c floatfin -n '__fish_use_subcommand' -a extensions -d 'Enable or disable shell extensions'
complete -c floatfin -n '__fish_use_subcommand' -a waydroid -d 'Android apps (Waydroid)'
complete -c floatfin -n '__fish_use_subcommand' -a tour -d 'Open the guided setup again'
complete -c floatfin -n '__fish_use_subcommand' -a notes -d 'Markdown notebook'
complete -c floatfin -n '__fish_use_subcommand' -a calculator -d 'Calculator, history and conversions'
complete -c floatfin -n '__fish_use_subcommand' -a clocks -d 'World clocks, timer and stopwatch'
complete -c floatfin -n '__fish_use_subcommand' -a webapps -d 'Turn a website into an app entry'
complete -c floatfin -n '__fish_use_subcommand' -a doctor -d 'Check the theme and the shell'
complete -c floatfin -n '__fish_use_subcommand' -a diag -d 'Write a read-only support report'
complete -c floatfin -n '__fish_use_subcommand' -a shortcuts -d 'Keyboard shortcuts, paged and searchable'
complete -c floatfin -n '__fish_use_subcommand' -a material -d 'Open the GTK4 appearance app'
complete -c floatfin -n '__fish_use_subcommand' -a centre -d 'Open the Control Centre'
complete -c floatfin -n '__fish_use_subcommand' -a news -d 'What changed in this image'
complete -c floatfin -n '__fish_use_subcommand' -a gdm -d 'Login screen wallpaper'
complete -c floatfin -n '__fish_use_subcommand' -a version -d 'Print the Floatfin release'
complete -c floatfin -n '__fish_use_subcommand' -a help -d 'Show the help'

# wallpaper
complete -c floatfin -n '__fish_seen_subcommand_from wallpaper' -a list -d 'List the shipped wallpapers'
complete -c floatfin -n '__fish_seen_subcommand_from wallpaper' -a current -d 'Print the wallpaper in use'
complete -c floatfin -n '__fish_seen_subcommand_from wallpaper' -a set -d 'Set one by name or path'
complete -c floatfin -n '__fish_seen_subcommand_from wallpaper' -a next -d 'Next wallpaper'
complete -c floatfin -n '__fish_seen_subcommand_from wallpaper' -a random -d 'Random wallpaper'
complete -c floatfin -n '__fish_seen_subcommand_from wallpaper' -a default -d 'Restore the shipped wallpaper'
complete -c floatfin -n '__fish_seen_subcommand_from wallpaper; and __fish_seen_subcommand_from set' \
    -a '(__floatfin_wallpapers)' -d 'Shipped wallpaper'
complete -c floatfin -n '__fish_seen_subcommand_from wallpaper; and __fish_seen_subcommand_from set' \
    -a '(__fish_complete_path)' -d 'Image file'

# theme
complete -c floatfin -n '__fish_seen_subcommand_from theme' -a apply -d 'Recolour from the wallpaper'
complete -c floatfin -n '__fish_seen_subcommand_from theme' -a color -d 'Recolour from one colour'
complete -c floatfin -n '__fish_seen_subcommand_from theme' -a preset -d 'Apply a shipped palette'
complete -c floatfin -n '__fish_seen_subcommand_from theme' -a layout -d 'Change the top bar layout'
complete -c floatfin -n '__fish_seen_subcommand_from theme' -a mode -d 'Dark, light or auto'
complete -c floatfin -n '__fish_seen_subcommand_from theme' -a scheme -d 'matugen scheme'
complete -c floatfin -n '__fish_seen_subcommand_from theme' -a update -d 'Refresh the user theme copy'
complete -c floatfin -n '__fish_seen_subcommand_from theme' -a contrast -d 'Measure secondary text contrast'
complete -c floatfin -n '__fish_seen_subcommand_from theme; and __fish_seen_subcommand_from preset' \
    -a '(__floatfin_presets)' -d 'Preset'
complete -c floatfin -n '__fish_seen_subcommand_from theme; and __fish_seen_subcommand_from layout' \
    -a '(__floatfin_layouts)' -d 'Layout'
complete -c floatfin -n '__fish_seen_subcommand_from theme; and __fish_seen_subcommand_from mode' \
    -a 'dark light auto toggle'
complete -c floatfin -n '__fish_seen_subcommand_from theme; and __fish_seen_subcommand_from scheme' \
    -a 'tonal-spot vibrant expressive content fidelity monochrome neutral rainbow fruit-salad'
complete -c floatfin -n '__fish_seen_subcommand_from theme; and __fish_seen_subcommand_from apply color' \
    -a '(__fish_complete_path)' -d 'Image file'

# appearance
complete -c floatfin -n '__fish_seen_subcommand_from appearance' -a show -d 'What is in use'
complete -c floatfin -n '__fish_seen_subcommand_from appearance' -a mode -d 'Light, dark or toggle'
complete -c floatfin -n '__fish_seen_subcommand_from appearance' -a theme -d 'GTK theme'
complete -c floatfin -n '__fish_seen_subcommand_from appearance' -a icons -d 'Icon theme'
complete -c floatfin -n '__fish_seen_subcommand_from appearance' -a reset -d 'Image defaults'
complete -c floatfin -n '__fish_seen_subcommand_from appearance' -a layout -d 'Desktop layout: gnome, macos, windows, android'
complete -c floatfin -n '__fish_seen_subcommand_from appearance; and __fish_seen_subcommand_from layout' \
    -a 'gnome macos windows android reset'
complete -c floatfin -n '__fish_seen_subcommand_from appearance; and __fish_seen_subcommand_from theme; and __fish_seen_subcommand_from set' \
    -a '(__floatfin_themes)' -d 'GTK theme'
complete -c floatfin -n '__fish_seen_subcommand_from appearance; and __fish_seen_subcommand_from icons; and __fish_seen_subcommand_from set' \
    -a '(__floatfin_icons)' -d 'Icon theme'

# night
complete -c floatfin -n '__fish_seen_subcommand_from night' -a on -d 'Turn the night light on'
complete -c floatfin -n '__fish_seen_subcommand_from night' -a off -d 'Turn the night light off'
complete -c floatfin -n '__fish_seen_subcommand_from night' -a toggle -d 'Toggle the night light'
complete -c floatfin -n '__fish_seen_subcommand_from night' -a set -d 'Temperature in kelvin'
complete -c floatfin -n '__fish_seen_subcommand_from night' -a show -d 'Settings'

# keyboard
complete -c floatfin -n '__fish_seen_subcommand_from keyboard' -a show -d 'Layouts in use'
complete -c floatfin -n '__fish_seen_subcommand_from keyboard' -a list -d 'Layouts this system knows'
complete -c floatfin -n '__fish_seen_subcommand_from keyboard' -a set -d 'Set one layout'
complete -c floatfin -n '__fish_seen_subcommand_from keyboard' -a reset -d 'System default'
complete -c floatfin -n '__fish_seen_subcommand_from keyboard; and __fish_seen_subcommand_from set' \
    -a '(localectl list-x11-keymap-layouts 2>/dev/null)' -d 'Layout'

# gdm
complete -c floatfin -n '__fish_seen_subcommand_from gdm' -a apply -d 'Use your wallpaper on the login screen'
complete -c floatfin -n '__fish_seen_subcommand_from gdm' -a status -d 'What the login screen uses'
complete -c floatfin -n '__fish_seen_subcommand_from gdm' -a reset -d 'Image default'

# performance
complete -c floatfin -n '__fish_seen_subcommand_from performance' -a on -d 'Animations off'
complete -c floatfin -n '__fish_seen_subcommand_from performance' -a off -d 'Animations on'
complete -c floatfin -n '__fish_seen_subcommand_from performance' -a status -d 'Current state'

# session
complete -c floatfin -n '__fish_seen_subcommand_from session' -a status -d 'Say whether a logout is waiting'
complete -c floatfin -n '__fish_seen_subcommand_from session' -a reload -d 'Ask the shell to reload the theme'
complete -c floatfin -n '__fish_seen_subcommand_from session' -a logout -d 'Log out now'

# extensions
complete -c floatfin -n '__fish_seen_subcommand_from extensions' -a list -d 'List the recommended extensions'
complete -c floatfin -n '__fish_seen_subcommand_from extensions' -a enable -d 'Enable an extension'
complete -c floatfin -n '__fish_seen_subcommand_from extensions' -a disable -d 'Disable an extension'
complete -c floatfin -n '__fish_seen_subcommand_from extensions' -a toggle -d 'Toggle an extension'
complete -c floatfin -n '__fish_seen_subcommand_from extensions' \
    -a 'user-theme dash-to-dock appindicator caffeine just-perfection' -d 'Extension'

# waydroid
complete -c floatfin -n '__fish_seen_subcommand_from waydroid' -a status -d 'Android support and firewall state'
complete -c floatfin -n '__fish_seen_subcommand_from waydroid' -a setup -d 'Guided setup and image download'
complete -c floatfin -n '__fish_seen_subcommand_from waydroid' -a start -d 'Start the Android session'
complete -c floatfin -n '__fish_seen_subcommand_from waydroid' -a stop -d 'Stop the Android session'
complete -c floatfin -n '__fish_seen_subcommand_from waydroid' -a ui -d 'Open the Android window'
complete -c floatfin -n '__fish_seen_subcommand_from waydroid' -a diagnose -d 'The same checks as floatfin doctor'

# diag and shortcuts
complete -c floatfin -n '__fish_seen_subcommand_from diag report support' -l stdout -s s -d 'Print the report instead of writing a file'
complete -c floatfin -n '__fish_seen_subcommand_from diag report support' -l output -s o -r -d 'Write the report to this file'
complete -c floatfin -n '__fish_seen_subcommand_from diag report support' -l help -s h -d 'Show the help'
complete -c floatfin -n '__fish_seen_subcommand_from keybinds shortcuts keys shortcut' -l search -s s -r -d 'Only lines that mention this word'
complete -c floatfin -n '__fish_seen_subcommand_from keybinds shortcuts keys shortcut' -l help -s h -d 'Show the help'
