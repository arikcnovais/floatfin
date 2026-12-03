# Completions for the cherry command (wallpaper, theme, appearance, night,
# keyboard, performance and the GTK4 app).

function __cherry_presets
    set -l dirs $HOME/.themes/Material-Gnome/themes /usr/share/themes/Material-Gnome/themes
    for dir in $dirs
        test -d $dir; or continue
        command ls -1 $dir 2>/dev/null | string replace -r '\.json$' ''
    end
end

function __cherry_layouts
    set -l dirs $HOME/.themes/Material-Gnome/gnome-shell/layouts /usr/share/themes/Material-Gnome/gnome-shell/layouts
    for dir in $dirs
        test -d $dir; or continue
        command ls -1 $dir 2>/dev/null | string replace -r '\.css$' '' | string match -v active-layout
    end
end

function __cherry_themes
    for dir in $HOME/.themes /usr/local/share/themes /usr/share/themes
        test -d $dir; or continue
        command ls -1 $dir 2>/dev/null
    end
end

function __cherry_icons
    for dir in $HOME/.icons /usr/local/share/icons /usr/share/icons
        test -d $dir; or continue
        command ls -1 $dir 2>/dev/null
    end
end

function __cherry_wallpapers
    set -l dir /usr/share/backgrounds/cerasus
    test -d $dir; or return
    command ls $dir | string match -r '.*\.(png|jpg|jpeg|webp)$'
end

complete -c cherry -f
complete -c cherry-material -f

complete -c cherry -n '__fish_use_subcommand' -a wallpaper -d 'Wallpapers'
complete -c cherry -n '__fish_use_subcommand' -a theme -d 'Material You colours (matugen)'
complete -c cherry -n '__fish_use_subcommand' -a appearance -d 'Theme, icons and light/dark mode'
complete -c cherry -n '__fish_use_subcommand' -a night -d 'GNOME night light'
complete -c cherry -n '__fish_use_subcommand' -a keyboard -d 'Keyboard layouts'
complete -c cherry -n '__fish_use_subcommand' -a performance -d 'Animations and performance mode'
complete -c cherry -n '__fish_use_subcommand' -a session -d 'Whether a logout is waiting'
complete -c cherry -n '__fish_use_subcommand' -a extensions -d 'Enable or disable shell extensions'
complete -c cherry -n '__fish_use_subcommand' -a waydroid -d 'Android apps (Waydroid)'
complete -c cherry -n '__fish_use_subcommand' -a tour -d 'Open the guided setup again'
complete -c cherry -n '__fish_use_subcommand' -a notes -d 'Markdown notebook'
complete -c cherry -n '__fish_use_subcommand' -a calculator -d 'Calculator, history and conversions'
complete -c cherry -n '__fish_use_subcommand' -a clocks -d 'World clocks, timer and stopwatch'
complete -c cherry -n '__fish_use_subcommand' -a webapps -d 'Turn a website into an app entry'
complete -c cherry -n '__fish_use_subcommand' -a doctor -d 'Check the theme and the shell'
complete -c cherry -n '__fish_use_subcommand' -a diag -d 'Write a read-only support report'
complete -c cherry -n '__fish_use_subcommand' -a shortcuts -d 'Keyboard shortcuts, paged and searchable'
complete -c cherry -n '__fish_use_subcommand' -a material -d 'Open the GTK4 appearance app'
complete -c cherry -n '__fish_use_subcommand' -a centre -d 'Open the Control Centre'
complete -c cherry -n '__fish_use_subcommand' -a news -d 'What changed in this image'
complete -c cherry -n '__fish_use_subcommand' -a gdm -d 'Login screen wallpaper'
complete -c cherry -n '__fish_use_subcommand' -a version -d 'Print the Cerasus release'
complete -c cherry -n '__fish_use_subcommand' -a help -d 'Show the help'

# wallpaper
complete -c cherry -n '__fish_seen_subcommand_from wallpaper' -a list -d 'List the shipped wallpapers'
complete -c cherry -n '__fish_seen_subcommand_from wallpaper' -a current -d 'Print the wallpaper in use'
complete -c cherry -n '__fish_seen_subcommand_from wallpaper' -a set -d 'Set one by name or path'
complete -c cherry -n '__fish_seen_subcommand_from wallpaper' -a next -d 'Next wallpaper'
complete -c cherry -n '__fish_seen_subcommand_from wallpaper' -a random -d 'Random wallpaper'
complete -c cherry -n '__fish_seen_subcommand_from wallpaper' -a default -d 'Restore the shipped wallpaper'
complete -c cherry -n '__fish_seen_subcommand_from wallpaper; and __fish_seen_subcommand_from set' \
    -a '(__cherry_wallpapers)' -d 'Shipped wallpaper'
complete -c cherry -n '__fish_seen_subcommand_from wallpaper; and __fish_seen_subcommand_from set' \
    -a '(__fish_complete_path)' -d 'Image file'

# theme
complete -c cherry -n '__fish_seen_subcommand_from theme' -a apply -d 'Recolour from the wallpaper'
complete -c cherry -n '__fish_seen_subcommand_from theme' -a color -d 'Recolour from one colour'
complete -c cherry -n '__fish_seen_subcommand_from theme' -a preset -d 'Apply a shipped palette'
complete -c cherry -n '__fish_seen_subcommand_from theme' -a layout -d 'Change the top bar layout'
complete -c cherry -n '__fish_seen_subcommand_from theme' -a shell -d 'The GNOME Shell theme'
complete -c cherry -n '__fish_seen_subcommand_from theme; and __fish_seen_subcommand_from shell' \
    -a 'Cerasus-Slate Cerasus-Slate-Light Material-Gnome default' -d 'Shell theme'
complete -c cherry -n '__fish_seen_subcommand_from theme' -a mode -d 'Dark, light or auto'
complete -c cherry -n '__fish_seen_subcommand_from theme' -a scheme -d 'matugen scheme'
complete -c cherry -n '__fish_seen_subcommand_from theme' -a update -d 'Refresh the user theme copy'
complete -c cherry -n '__fish_seen_subcommand_from theme' -a contrast -d 'Measure secondary text contrast'
complete -c cherry -n '__fish_seen_subcommand_from theme; and __fish_seen_subcommand_from preset' \
    -a '(__cherry_presets)' -d 'Preset'
complete -c cherry -n '__fish_seen_subcommand_from theme; and __fish_seen_subcommand_from layout' \
    -a '(__cherry_layouts)' -d 'Layout'
complete -c cherry -n '__fish_seen_subcommand_from theme; and __fish_seen_subcommand_from mode' \
    -a 'dark light auto toggle'
complete -c cherry -n '__fish_seen_subcommand_from theme; and __fish_seen_subcommand_from scheme' \
    -a 'tonal-spot vibrant expressive content fidelity monochrome neutral rainbow fruit-salad'
complete -c cherry -n '__fish_seen_subcommand_from theme; and __fish_seen_subcommand_from apply color' \
    -a '(__fish_complete_path)' -d 'Image file'

# appearance
complete -c cherry -n '__fish_seen_subcommand_from appearance' -a show -d 'What is in use'
complete -c cherry -n '__fish_seen_subcommand_from appearance' -a mode -d 'Light, dark or toggle'
complete -c cherry -n '__fish_seen_subcommand_from appearance' -a theme -d 'GTK theme'
complete -c cherry -n '__fish_seen_subcommand_from appearance' -a icons -d 'Icon theme'
complete -c cherry -n '__fish_seen_subcommand_from appearance' -a reset -d 'Image defaults'
complete -c cherry -n '__fish_seen_subcommand_from appearance' -a layout -d 'Desktop layout: gnome, macos, windows, android'
complete -c cherry -n '__fish_seen_subcommand_from appearance; and __fish_seen_subcommand_from layout' \
    -a 'gnome macos windows android reset'
complete -c cherry -n '__fish_seen_subcommand_from appearance; and __fish_seen_subcommand_from theme; and __fish_seen_subcommand_from set' \
    -a '(__cherry_themes)' -d 'GTK theme'
complete -c cherry -n '__fish_seen_subcommand_from appearance; and __fish_seen_subcommand_from icons; and __fish_seen_subcommand_from set' \
    -a '(__cherry_icons)' -d 'Icon theme'

# night
complete -c cherry -n '__fish_seen_subcommand_from night' -a on -d 'Turn the night light on'
complete -c cherry -n '__fish_seen_subcommand_from night' -a off -d 'Turn the night light off'
complete -c cherry -n '__fish_seen_subcommand_from night' -a toggle -d 'Toggle the night light'
complete -c cherry -n '__fish_seen_subcommand_from night' -a set -d 'Temperature in kelvin'
complete -c cherry -n '__fish_seen_subcommand_from night' -a show -d 'Settings'

# keyboard
complete -c cherry -n '__fish_seen_subcommand_from keyboard' -a show -d 'Layouts in use'
complete -c cherry -n '__fish_seen_subcommand_from keyboard' -a list -d 'Layouts this system knows'
complete -c cherry -n '__fish_seen_subcommand_from keyboard' -a set -d 'Set one layout'
complete -c cherry -n '__fish_seen_subcommand_from keyboard' -a reset -d 'System default'
complete -c cherry -n '__fish_seen_subcommand_from keyboard; and __fish_seen_subcommand_from set' \
    -a '(localectl list-x11-keymap-layouts 2>/dev/null)' -d 'Layout'

# gdm
complete -c cherry -n '__fish_seen_subcommand_from gdm' -a apply -d 'Use your wallpaper on the login screen'
complete -c cherry -n '__fish_seen_subcommand_from gdm' -a status -d 'What the login screen uses'
complete -c cherry -n '__fish_seen_subcommand_from gdm' -a reset -d 'Image default'

# performance
complete -c cherry -n '__fish_seen_subcommand_from performance' -a on -d 'Animations off'
complete -c cherry -n '__fish_seen_subcommand_from performance' -a off -d 'Animations on'
complete -c cherry -n '__fish_seen_subcommand_from performance' -a status -d 'Current state'

# session
complete -c cherry -n '__fish_seen_subcommand_from session' -a status -d 'Say whether a logout is waiting'
complete -c cherry -n '__fish_seen_subcommand_from session' -a reload -d 'Ask the shell to reload the theme'
complete -c cherry -n '__fish_seen_subcommand_from session' -a logout -d 'Log out now'

# extensions
complete -c cherry -n '__fish_seen_subcommand_from extensions' -a list -d 'List the recommended extensions'
complete -c cherry -n '__fish_seen_subcommand_from extensions' -a enable -d 'Enable an extension'
complete -c cherry -n '__fish_seen_subcommand_from extensions' -a disable -d 'Disable an extension'
complete -c cherry -n '__fish_seen_subcommand_from extensions' -a toggle -d 'Toggle an extension'
complete -c cherry -n '__fish_seen_subcommand_from extensions' \
    -a 'user-theme dash-to-dock appindicator caffeine just-perfection' -d 'Extension'

# waydroid
complete -c cherry -n '__fish_seen_subcommand_from waydroid' -a status -d 'Android support and firewall state'
complete -c cherry -n '__fish_seen_subcommand_from waydroid' -a setup -d 'Guided setup and image download'
complete -c cherry -n '__fish_seen_subcommand_from waydroid' -a start -d 'Start the Android session'
complete -c cherry -n '__fish_seen_subcommand_from waydroid' -a stop -d 'Stop the Android session'
complete -c cherry -n '__fish_seen_subcommand_from waydroid' -a ui -d 'Open the Android window'
complete -c cherry -n '__fish_seen_subcommand_from waydroid' -a diagnose -d 'The same checks as cherry doctor'

# diag and shortcuts
complete -c cherry -n '__fish_seen_subcommand_from diag report support' -l stdout -s s -d 'Print the report instead of writing a file'
complete -c cherry -n '__fish_seen_subcommand_from diag report support' -l output -s o -r -d 'Write the report to this file'
complete -c cherry -n '__fish_seen_subcommand_from diag report support' -l help -s h -d 'Show the help'
complete -c cherry -n '__fish_seen_subcommand_from keybinds shortcuts keys shortcut' -l search -s s -r -d 'Only lines that mention this word'
complete -c cherry -n '__fish_seen_subcommand_from keybinds shortcuts keys shortcut' -l help -s h -d 'Show the help'
