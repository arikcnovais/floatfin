#!/usr/bin/bash
# Put the Floatblue appearance back on an account, and optionally on the machine.
#
# The image ships the Flat Remix themes and icons and machine-wide dconf
# defaults, but an account that has ever used another theme keeps values of its
# own, and those always win: gtk-theme, icon-theme, the font, the cursor, plus
# the ~/.config/gtk-3.0/colors.css and gtk.css a Breeze or KDE setup leaves
# behind (which repaint every GTK3 and GTK4 window on top of the theme). This
# script resets exactly those, and nothing else.
#
#   ./apply-floatblue-appearance.sh                    this account, Aqua
#   ./apply-floatblue-appearance.sh --colour orange another Flat Remix colour
#   sudo ./apply-floatblue-appearance.sh --system      machine defaults as well
#
# Every file it replaces is copied to ~/.config/floatblue/theme-backup-<stamp>/
# first. Running it twice is harmless.
set -euo pipefail

COLOUR=blue
ICONS=Flat-Remix-Blue-Dark
FONT="Inter 11"
MONO_FONT="JetBrains Mono 11"
DO_BACKUP=1
DO_SYSTEM=0
CFG="${XDG_CONFIG_HOME:-$HOME/.config}"
STAMP="$(date +%Y%m%d-%H%M%S)"
BACKUP_DIR="$CFG/floatblue/theme-backup-$STAMP"
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
WALLPAPER="/usr/share/backgrounds/floatblue/brazil-lencois-maranhenses-day.jpg"

say() {
    printf 'floatblue: %s\n' "$*"
}

warn() {
    printf 'warning: %s\n' "$*" >&2
}

die() {
    printf 'error: %s\n' "$*" >&2
    exit 1
}

usage() {
    cat <<EOF
usage: $(basename "$0") [options]
       sudo $(basename "$0") --system

  --colour NAME   one of: blue cyan green orange red teal violet yellow
                  (default: blue)
  --icons NAME    icon theme to set (default: Flat-Remix-Blue-Dark)
  --no-backup     do not copy the replaced files to ~/.config/floatblue
  --system        write the machine-wide GTK3, GTK4 and dconf defaults; needs
                  sudo, and is the only mode root runs (the account half is
                  configured by running the script as yourself, without sudo)
  -h, --help      this text
EOF
}

while (( $# )); do
    case "$1" in
        --colour)
            [[ $# -ge 2 ]] || die "--colour needs a name"
            COLOUR="$2"
            shift 2
            ;;
        --icons)
            [[ $# -ge 2 ]] || die "--icons needs a name"
            ICONS="$2"
            shift 2
            ;;
        --no-backup)
            DO_BACKUP=0
            shift
            ;;
        --system)
            DO_SYSTEM=1
            shift
            ;;
        -h | --help)
            usage
            exit 0
            ;;
        *)
            die "unknown argument: $1 (try --help)"
            ;;
    esac
done

# Root's HOME is root's. The account half must be the account's own, so the two
# halves never mix in one run.
if (( DO_SYSTEM == 0 )); then
    [[ $EUID -ne 0 ]] || die "run this as yourself, not with sudo; root's copy belongs to '--system'"
elif (( EUID != 0 )); then
    die "--system writes /etc: rerun as sudo bash $0 --system"
fi

# Flat Remix names its directories after the colour, capitalised: Blue, Cyan.
colour_title() {
    case "$1" in
        blue) printf 'Blue' ;;
        cyan) printf 'Cyan' ;;
        green) printf 'Green' ;;
        orange) printf 'Orange' ;;
        red) printf 'Red' ;;
        teal) printf 'Teal' ;;
        violet) printf 'Violet' ;;
        yellow) printf 'Yellow' ;;
        *) return 1 ;;
    esac
}

TITLE="$(colour_title "$COLOUR")" || die "unknown colour: $COLOUR"
THEME="Flat-Remix-GTK-$TITLE-Dark"

find_theme() {
    local dir

    for dir in \
        "$HOME/.themes/$THEME" \
        "$HOME/.local/share/themes/$THEME" \
        /usr/local/share/themes/"$THEME" \
        /usr/share/themes/"$THEME"; do
        if [[ -d "$dir/gtk-3.0" || -d "$dir/gtk-4.0" ]]; then
            printf '%s\n' "$dir"
            return 0
        fi
    done
    return 1
}

find_icons() {
    local dir

    for dir in "$HOME/.local/share/icons/$ICONS" /usr/local/share/icons/"$ICONS" /usr/share/icons/"$ICONS"; do
        if [[ -f "$dir/index.theme" ]]; then
            return 0
        fi
    done
    return 1
}

backup_file() {
    local name="$1" path="$2"

    [[ $DO_BACKUP -eq 1 ]] || return 0
    [[ -e "$path" && ! -L "$path" ]] || return 0
    mkdir -p "$(dirname "$BACKUP_DIR/$name")"
    cp -a "$path" "$BACKUP_DIR/$name"
}

# gtk.css and colors.css written by a Breeze or KDE setup, on top of whichever
# theme GTK loads. Left in place they repaint the windows the theme was meant to
# colour, so they are removed; a file that is clearly the user's own is kept and
# reported instead.
stale_css() {
    grep -qiE 'breeze|windows 7|colors\.css' "$1" 2>/dev/null
}

gtk3_settings() {
    cat <<EOF
[Settings]
gtk-theme-name=$THEME
gtk-icon-theme-name=$ICONS
gtk-font-name=$FONT
gtk-cursor-theme-name=Adwaita
gtk-cursor-theme-size=24
gtk-application-prefer-dark-theme=1
gtk-decoration-layout=appmenu:minimize,maximize,close
gtk-enable-animations=true
gtk-enable-event-sounds=1
gtk-enable-input-feedback-sounds=0
gtk-primary-button-warps-slider=true
gtk-xft-antialias=1
gtk-xft-hinting=1
gtk-xft-hintstyle=hintslight
gtk-xft-rgba=rgb
gtk-xft-dpi=98304
EOF
}

# GTK4 has no theme directory lookup: libadwaita only reads the stylesheet in
# ~/.config/gtk-4.0, so the theme's file is linked there.
gtk4_settings() {
    cat <<EOF
[Settings]
gtk-theme-name=$THEME
gtk-icon-theme-name=$ICONS
gtk-font-name=$FONT
gtk-cursor-theme-name=Adwaita
gtk-cursor-theme-size=24
gtk-application-prefer-dark-theme=1
gtk-decoration-layout=appmenu:minimize,maximize,close
gtk-enable-animations=true
gtk-primary-button-warps-slider=true
gtk-xft-dpi=98304
EOF
}

link_gtk4() {
    local name="$1" target="$2"

    if [[ -e "$CFG/gtk-4.0/$name" && ! -L "$CFG/gtk-4.0/$name" ]]; then
        warn "keeping the existing $CFG/gtk-4.0/$name"
        return 0
    fi
    ln -sfn "$target" "$CFG/gtk-4.0/$name"
}

has_schema() {
    # Not `grep -q`: it exits at the first match, and with pipefail the broken
    # pipe makes the whole test fail, reporting an installed schema as missing.
    gsettings list-schemas 2>/dev/null | grep -Fx "$1" >/dev/null
}

set_key() {
    local schema="$1" key="$2" value="$3"

    if ! has_schema "$schema"; then
        warn "$schema is not installed; $key was not set"
        return 0
    fi
    gsettings set "$schema" "$key" "$value" 2>/dev/null \
        || warn "$schema $key could not be set"
}

apply_user() {
    local dir name file theme_dir

    # The theme and the icons come with the image. When this script is run from
    # a Floatblue checkout on a machine without them, the checkout's own
    # installers put them in the user's home instead.
    if ! theme_dir="$(find_theme)"; then
        if [[ -x "$SCRIPT_DIR/files/scripts/install-flat-remix-themes.sh" ]]; then
            say "Flat Remix is not installed; unpacking it into $HOME/.local/share"
            THEMES_DIR="$HOME/.local/share/themes" \
                ICONS_DIR="$HOME/.local/share/icons" \
                bash "$SCRIPT_DIR/files/scripts/install-flat-remix-themes.sh"
            theme_dir="$(find_theme)" || die "$THEME still is not installed"
        else
            die "$THEME is not installed; run ./apply-to-gnome.sh from a Floatblue checkout"
        fi
    fi

    if ! find_icons; then
        find_icons || warn "$ICONS is not installed; the name is still set but GTK will fall back"
    fi

    say "theme $THEME from $theme_dir"

    for dir in gtk-3.0 gtk-4.0; do
        for name in gtk.css colors.css; do
            file="$CFG/$dir/$name"
            [[ -f "$file" && ! -L "$file" ]] || continue
            if stale_css "$file"; then
                backup_file "$dir/$name" "$file"
                rm -f "$file"
                say "removed the stale $dir/$name"
            else
                warn "keeping $file; it overrides the theme's own stylesheet"
            fi
        done
    done

    mkdir -p "$CFG/gtk-3.0" "$CFG/gtk-4.0"
    backup_file gtk-3.0/settings.ini "$CFG/gtk-3.0/settings.ini"
    backup_file gtk-4.0/settings.ini "$CFG/gtk-4.0/settings.ini"
    gtk3_settings >"$CFG/gtk-3.0/settings.ini"
    gtk4_settings >"$CFG/gtk-4.0/settings.ini"

    # Libadwaita apps read the sheet Flat Remix keeps in libadwaita/gtk.css, with
    # its assets beside it; gtk-4.0/gtk.css is the plain GTK4 fallback.
    for name in gtk.css gtk-dark.css; do
        source=""
        for candidate in "$theme_dir/libadwaita/$name" "$theme_dir/gtk-4.0/$name"; do
            [[ -f "$candidate" ]] && source="$candidate" && break
        done
        [[ -n "$source" ]] || continue
        link_gtk4 "$name" "$source"
    done
    for assets in "$theme_dir/libadwaita/assets" "$theme_dir/gtk-4.0/assets"; do
        [[ -d "$assets" ]] || continue
        link_gtk4 assets "$assets"
        break
    done
    # Flatpak sandboxes cannot see /usr/share/themes, so hand the theme to
    # floatblue, which copies it under the home directory and points these same
    # GTK4 links there.
    if command -v flatpak >/dev/null 2>&1 && command -v floatblue >/dev/null 2>&1; then
        FLOATBLUE_THEMES_DIR="$(dirname "$theme_dir")" \
            floatblue theme flatpak >/dev/null 2>&1 \
            || warn "the Flatpak theme copy could not be refreshed"
    fi
    say "GTK3 and GTK4 settings written to $CFG"

    # xsettingsd and GTK2 are only touched when the account already uses them:
    # both then hold the same stale values and would keep old apps out of step.
    if [[ -f "$CFG/xsettingsd/xsettingsd.conf" ]]; then
        backup_file xsettingsd/xsettingsd.conf "$CFG/xsettingsd/xsettingsd.conf"
        cat >"$CFG/xsettingsd/xsettingsd.conf" <<EOF
Gdk/UnscaledDPI 98304
Gdk/WindowScalingFactor 1
Gtk/EnableAnimations 1
Gtk/DecorationLayout "appmenu:minimize,maximize,close"
Net/ThemeName "$THEME"
Gtk/PrimaryButtonWarpsSlider 1
Gtk/ToolbarStyle 3
Gtk/MenuImages 1
Gtk/ButtonImages 1
Net/CursorBlinkTime 1000
Net/CursorBlink 1
Gtk/CursorThemeSize 24
Gtk/CursorThemeName "Adwaita"
Net/SoundThemeName "freedesktop"
Net/IconThemeName "$ICONS"
Gtk/FontName "$FONT"
EOF
        say "xsettingsd.conf updated"
    fi

    # Flat Remix ships no GTK2 stylesheet, so gtk-theme-name stays as it is there;
    # the icons, font and cursor are what keep old apps looking like the rest.
    if [[ -f "$HOME/.gtkrc-2.0" ]]; then
        backup_file ..gtkrc-2.0 "$HOME/.gtkrc-2.0"
        python3 - "$HOME/.gtkrc-2.0" "$ICONS" "$FONT" <<'PY'
import pathlib
import sys

path = pathlib.Path(sys.argv[1])
values = {
    "gtk-icon-theme-name": '"%s"' % sys.argv[2],
    "gtk-font-name": '"%s"' % sys.argv[3],
    "gtk-cursor-theme-name": '"Adwaita"',
    "gtk-cursor-theme-size": "24",
    "gtk-sound-theme-name": '"freedesktop"',
}
lines, seen = [], set()
for line in path.read_text().splitlines():
    key = line.split("=", 1)[0].strip()
    if key in values:
        lines.append("%s=%s" % (key, values[key]))
        seen.add(key)
    else:
        lines.append(line)
for key, value in values.items():
    if key not in seen:
        lines.append("%s=%s" % (key, value))
path.write_text("\n".join(lines) + "\n")
PY
        say "$HOME/.gtkrc-2.0 updated"
    fi

    # GNOME settings
    if command -v gsettings >/dev/null 2>&1; then
        set_key org.gnome.desktop.interface gtk-theme "'$THEME'"
        set_key org.gnome.desktop.interface icon-theme "'$ICONS'"
        set_key org.gnome.desktop.interface color-scheme "'prefer-dark'"
        set_key org.gnome.desktop.interface font-name "'$FONT'"
        set_key org.gnome.desktop.interface document-font-name "'$FONT'"
        set_key org.gnome.desktop.interface monospace-font-name "'$MONO_FONT'"
        set_key org.gnome.desktop.interface cursor-theme "'Adwaita'"
        set_key org.gnome.desktop.interface cursor-size 24
        set_key org.gnome.desktop.wm.preferences button-layout "'appmenu:minimize,maximize,close'"
        set_key org.gnome.desktop.wm.preferences titlebar-font "'Inter Bold 11'"
        if [[ -f "$WALLPAPER" ]]; then
            set_key org.gnome.desktop.background picture-uri "'file://$WALLPAPER'"
            set_key org.gnome.desktop.background picture-uri-dark "'file://$WALLPAPER'"
            set_key org.gnome.desktop.background primary-color "'#0f1416'"
            set_key org.gnome.desktop.screensaver picture-uri "'file://$WALLPAPER'"
            set_key org.gnome.desktop.screensaver primary-color "'#0f1416'"
        fi
        set_key org.gnome.shell.extensions.user-theme name "'$THEME'"

        if command -v gnome-extensions >/dev/null 2>&1; then
            gnome-extensions enable user-theme@gnome-shell-extensions.gcampax.github.com \
                >/dev/null 2>&1 || warn "the User Themes extension could not be enabled"
        fi
    else
        warn "gsettings is missing; the GTK files are set but GNOME was left alone"
    fi

    if [[ $DO_BACKUP -eq 1 && -d "$BACKUP_DIR" ]]; then
        say "previous files kept in $BACKUP_DIR"
    fi

    cat <<EOF

Done. Open apps pick the theme up when they are restarted, and GTK3 apps need
a new login.

  floatblue theme color orange      another Flat Remix colour
  floatblue theme mode light        the light variant
  floatblue-material                the GTK4 appearance app
EOF
}

# The machine half: the same values in the two places a session reads before it
# has any per-user setting, /etc/gtk-*\/settings.ini and dconf's local database,
# plus the GDM database the greeter reads.
apply_system() {
    local block=""

    if [[ -f "$WALLPAPER" ]]; then
        block="
[org/gnome/desktop/background]
picture-uri='file://$WALLPAPER'
picture-uri-dark='file://$WALLPAPER'
primary-color='#0f1416'
"
    fi

    install -d -m 755 /etc/gtk-3.0 /etc/gtk-4.0
    gtk3_settings >/etc/gtk-3.0/settings.ini
    gtk4_settings >/etc/gtk-4.0/settings.ini

    install -d -m 755 /etc/dconf/db/local.d /etc/dconf/db/gdm.d /etc/dconf/profile

    cat >/etc/dconf/db/local.d/00-floatblue-gnome <<EOF
# Written by apply-floatblue-appearance.sh. Defaults, not locks: anything set with
# gsettings or floatblue wins for the user.
[org/gnome/desktop/interface]
gtk-theme='$THEME'
icon-theme='$ICONS'
color-scheme='prefer-dark'
font-name='$FONT'
document-font-name='$FONT'
monospace-font-name='$MONO_FONT'
cursor-theme='Adwaita'
cursor-size=24

[org/gnome/desktop/wm/preferences]
button-layout='appmenu:minimize,maximize,close'
titlebar-font='Inter Bold 11'
$block
EOF

    cat >/etc/dconf/db/gdm.d/01-floatblue-login <<EOF
# Written by apply-floatblue-appearance.sh: the greeter's GTK3 widgets.
[org/gnome/desktop/interface]
gtk-theme='$THEME'
icon-theme='$ICONS'
color-scheme='prefer-dark'
font-name='$FONT'
cursor-theme='Adwaita'
cursor-size=24
$block
EOF

    # Without its own profile GDM never reads the database above.
    if [[ ! -f /etc/dconf/profile/gdm ]]; then
        cat >/etc/dconf/profile/gdm <<'EOF'
user-db:user
system-db:gdm
file-db:/usr/share/gdm/greeter-dconf-defaults
EOF
        say "created /etc/dconf/profile/gdm"
    elif ! grep -qx 'system-db:gdm' /etc/dconf/profile/gdm; then
        printf 'system-db:gdm\n' >>/etc/dconf/profile/gdm
        say "added system-db:gdm to /etc/dconf/profile/gdm"
    fi

    # The user profile only reads system-db:local when it says so.
    if [[ -f /etc/dconf/profile/user ]] && ! grep -qx 'system-db:local' /etc/dconf/profile/user; then
        printf 'system-db:local\n' >>/etc/dconf/profile/user
        say "added system-db:local to /etc/dconf/profile/user"
    fi

    dconf update
    say "machine defaults written for $THEME and dconf recompiled"
    say "run this script once more without sudo to set your own account"
}

if (( DO_SYSTEM == 1 )); then
    apply_system
else
    apply_user
fi
