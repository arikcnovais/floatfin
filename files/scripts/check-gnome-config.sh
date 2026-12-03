#!/usr/bin/bash
set -euo pipefail

# Last check before the image is committed.
#
# The desktop is a set of files across several packages, so a missing stylesheet
# or a typo in the GTK4 app would otherwise only surface at login. This script
# fails the build on anything the user would notice immediately.
#
# Overridable for testing: THEME_DIR, ICONS_DIR, DCONF_DIR, GTK3_FILE, GTK4_FILE,
# APP, CLI, LIBEXEC_DIR, UNIT_DIR.

THEME_DIR="${THEME_DIR:-/usr/share/themes/Arc-Aqua-Dark}"
ICONS_DIR="${ICONS_DIR:-/usr/share/icons}"
DCONF_DIR="${DCONF_DIR:-/etc/dconf/db/local.d}"
GTK3_FILE="${GTK3_FILE:-/etc/gtk-3.0/settings.ini}"
GTK4_FILE="${GTK4_FILE:-/etc/gtk-4.0/settings.ini}"
GDM_HELPER="${GDM_HELPER:-/usr/libexec/cerasus/gdm-wallpaper}"
GDM_THEME="${GDM_THEME:-/usr/libexec/cerasus/gdm-theme}"
GDM_DCONF="${GDM_DCONF:-/etc/dconf/db/gdm.d/01-cerasus-login}"
GDM_PROFILE="${GDM_PROFILE:-/etc/dconf/profile/gdm}"
GRESOURCE_FILE="${GRESOURCE_FILE:-/usr/share/gnome-shell/gnome-shell-theme.gresource}"
WALLPAPER_FILE="${WALLPAPER_FILE:-/usr/share/backgrounds/cerasus/minimal-lake-vector-art.jpg}"
WALLPAPER_DIR="${WALLPAPER_DIR:-/usr/share/backgrounds/cerasus}"
BACKGROUNDS_XML="${BACKGROUNDS_XML:-/usr/share/gnome-background-properties/cerasus.xml}"
PIXMAP="${PIXMAP:-/usr/share/pixmaps/cerasus.png}"
ASCII_ART="${ASCII_ART:-/usr/share/cerasus/ascii.txt}"
KEYBINDS_FILE="${KEYBINDS_FILE:-/usr/share/cerasus/keybinds.txt}"
APP="${APP:-/usr/bin/cherry-material}"
CENTRE="${CENTRE:-/usr/bin/cherry-control-centre}"
NEWS="${NEWS:-/usr/bin/cherry-news}"
TOUR="${TOUR:-/usr/bin/cherry-tour}"
CALCULATOR="${CALCULATOR:-/usr/bin/cherry-calculator}"
CLOCKS="${CLOCKS:-/usr/bin/cherry-clocks}"
NOTES="${NOTES:-/usr/bin/cherry-notes}"
WEBAPPS="${WEBAPPS:-/usr/bin/cherry-webapps}"
WEBAPP_LAUNCH="${WEBAPP_LAUNCH:-/usr/libexec/cerasus/webapp-launch}"
CLI="${CLI:-/usr/bin/cherry}"
EGO="${EGO:-/usr/bin/ego}"
EPRO="${EPRO:-/usr/bin/epro}"
KITS="${KITS:-/usr/share/cerasus/kits.tsv}"
TOUR_AUTOSTART="${TOUR_AUTOSTART:-/etc/xdg/autostart/io.github.cerasus.Tour.desktop}"
LIBEXEC_DIR="${LIBEXEC_DIR:-/usr/libexec/cerasus}"
UNIT_DIR="${UNIT_DIR:-/usr/lib/systemd/user}"
DESKTOP_DIR="${DESKTOP_DIR:-/usr/share/applications}"
THEMES_DIR="${THEMES_DIR:-/usr/share/themes}"

warnings=0
failures=0

fail() {
    printf 'error: %s\n' "$*" >&2
    failures=$((failures + 1))
}

warn() {
    printf 'warning: %s\n' "$*" >&2
    warnings=$((warnings + 1))
}

# Theme
#
# Arc is the GTK theme, and each installed colour also carries the shell
# stylesheet this repository generates for it, because the packages do not
# ship one.
for file in gtk-3.0/gtk.css gtk-4.0/gtk.css index.theme gnome-shell/gnome-shell.css; do
    [[ -r "$THEME_DIR/$file" ]] || fail "$THEME_DIR/$file is missing"
done

if [[ -r "$THEME_DIR/gnome-shell/gnome-shell.css" ]]; then
    grep -q '^#panel' "$THEME_DIR/gnome-shell/gnome-shell.css" \
        || fail "$THEME_DIR/gnome-shell/gnome-shell.css has no top bar rules"
fi

# Every colour Appearance offers is a name written straight into gsettings, so
# a missing directory is a dead button.
for colour in Arc-Aqua Arc-Blue-sky Arc-Casablanca Arc-Crimson Arc-Emerald \
    Arc-Pink Arc-Purpley Arc-Tangerine; do
    [[ -d "$THEMES_DIR/$colour-Dark" ]] \
        || fail "$THEMES_DIR/$colour-Dark is missing; the colour picker would break"
done

# Slate is shipped by us rather than downloaded, so a missing file is a typo in
# the repository, not a failed fetch. Both variants are selectable names in
# `cherry theme shell`; the light one is a separate file because the User
# Themes extension loads one stylesheet per session.
for slate in Cerasus-Slate Cerasus-Slate-Light; do
    slate_css="$THEMES_DIR/$slate/gnome-shell/gnome-shell.css"
    [[ -r "$slate_css" ]] || fail "$slate_css is missing; cherry theme shell cannot select it"
    if [[ -r "$slate_css" ]]; then
        grep -q '^#panel' "$slate_css" \
            || fail "$slate_css has no top bar rules; the theme would look unstyled"
    fi
done

# Icons

[[ -s "$ICONS_DIR/Surpa/index.theme" ]] \
    || warn "Surpa is not installed; Papirus and then Adwaita are the fallback"
[[ -d "$ICONS_DIR/Papirus-Dark" || -d "$ICONS_DIR/Papirus" ]] \
    || warn "Papirus is not installed either; icons fall back to Adwaita"

# Desktop layouts are extension switches, so the two shapes that need a package
# are only useful when it is installed. A missing one is a warning, not a
# failure: the layout falls back to the dock and says so.
EXTENSIONS_DIR="${EXTENSIONS_DIR:-/usr/share/gnome-shell/extensions}"
for uuid in dash-to-panel@jderose9.github.com tiling-assistant@leleat-on-github; do
    [[ -d "$EXTENSIONS_DIR/$uuid" ]] \
        || warn "the $uuid extension is not installed; that layout falls back"
done

# GTK settings point at something that exists

for file in "$GTK3_FILE" "$GTK4_FILE"; do
    [[ -r "$file" ]] || { fail "$file is missing"; continue; }
    theme="$(sed -n 's/^gtk-theme-name=//p' "$file" | tail -1)"
    icons="$(sed -n 's/^gtk-icon-theme-name=//p' "$file" | tail -1)"
    [[ -n "$theme" && -d "$THEMES_DIR/$theme" ]] \
        || fail "$file names a GTK theme that is not installed ($theme)"
    [[ -n "$icons" && -d "$ICONS_DIR/$icons" ]] \
        || fail "$file names an icon theme that is not installed ($icons)"
done

# dconf defaults

for file in "$DCONF_DIR"/00-cerasus-gnome "$DCONF_DIR"/01-cerasus-extensions; do
    [[ -r "$file" ]] || fail "$file is missing"
done

# The GTK4 app and the command

for file in "$APP" "$CENTRE" "$NEWS" "$TOUR" "$CALCULATOR" "$CLOCKS" \
    "$NOTES" "$WEBAPPS" "$CLI" "$EGO" "$EPRO" \
    "$GDM_HELPER" "$GDM_THEME" "$WEBAPP_LAUNCH" \
    "$LIBEXEC_DIR/theme-setup" "$LIBEXEC_DIR/set-default-shell" \
    "$LIBEXEC_DIR/session-refresh" "$LIBEXEC_DIR/waydroid-setup" \
    "$LIBEXEC_DIR/tour-autostart"; do
    [[ -x "$file" ]] || fail "$file is missing or not executable"
done
for file in "$GDM_HELPER" "$GDM_THEME" "$LIBEXEC_DIR/session-refresh" \
    "$LIBEXEC_DIR/waydroid-setup" "$LIBEXEC_DIR/tour-autostart" \
    "$WEBAPP_LAUNCH"; do
    [[ -x "$file" ]] || continue
    bash -n "$file" || fail "$file does not parse"
done
# The wizard is only useful if the session will actually open it once.
[[ -r "$TOUR_AUTOSTART" ]] || fail "$TOUR_AUTOSTART is missing"
if [[ -r "$TOUR_AUTOSTART" ]] && ! grep -q 'X-GNOME-Autostart' "$TOUR_AUTOSTART"; then
    fail "$TOUR_AUTOSTART is not a GNOME autostart entry"
fi
# The login screen has its own dconf database; without this file the greeter
# falls back to whatever GDM was built with.
[[ -r "$GDM_DCONF" ]] || fail "$GDM_DCONF is missing"
# A system database only reaches the greeter when GDM has its own profile, so
# both the profile and the Arc theme name have to be there or the login screen
# falls back to Adwaita.
[[ -r "$GDM_PROFILE" ]] || fail "$GDM_PROFILE is missing"
grep -q 'system-db:gdm' "$GDM_PROFILE" \
    || fail "$GDM_PROFILE does not load the gdm system database"
grep -q "gtk-theme='Arc-" "$GDM_DCONF" \
    || fail "$GDM_DCONF does not set an Arc GTK theme"
grep -q "icon-theme='Surpa'" "$GDM_DCONF" \
    || fail "$GDM_DCONF does not set the Surpa icon theme"
# The greeter's picture and its shell styling are compiled into the shell
# theme, not read from dconf: GNOME 51 draws #lockDialogGroup with a colour.
# The bundle is only healthy if it still carries the wallpaper and every
# resource the shipped one had, which is what the installer checks before it
# installs anything.
if [[ -r "$GRESOURCE_FILE" ]]; then
    # The image installs glib2-devel for these two tools, and its build step is
    # what bakes the theme in. A missing tool here means that step was skipped,
    # which would leave the login screen unthemed without anyone noticing.
    command -v gresource >/dev/null 2>&1 \
        || fail "gresource is missing; the login theme was never built (glib2-devel is skipped)"
    gresource list "$GRESOURCE_FILE" | grep -q '/cerasus-login\.jpg$' \
        || fail "the login theme is not applied: $GRESOURCE_FILE has no login wallpaper"
    [[ -r "$GRESOURCE_FILE.cerasus-orig" ]] \
        || warn "no $GRESOURCE_FILE.cerasus-orig; the login theme cannot be reverted"
else
    warn "$GRESOURCE_FILE is missing; the login screen keeps the shell default"
fi

# Branding: a dconf default that points at a file nobody installed is a black
# desktop, and an empty fastfetch logo is a blank card.
[[ -r "$WALLPAPER_FILE" ]] || fail "$WALLPAPER_FILE is missing"
grep -Fq "file://$WALLPAPER_FILE" "$DCONF_DIR/00-cerasus-gnome" \
    || fail "$DCONF_DIR/00-cerasus-gnome does not use $WALLPAPER_FILE"

# GNOME Settings reads the wallpaper picker from this XML. Every entry has to
# point at a file that exists, or the picker shows a blank tile.
[[ -r "$BACKGROUNDS_XML" ]] || fail "$BACKGROUNDS_XML is missing"
if [[ -r "$BACKGROUNDS_XML" ]]; then
    python3 - "$BACKGROUNDS_XML" "$WALLPAPER_DIR" <<'PY' || fail "$BACKGROUNDS_XML is not a usable wallpaper list"
import sys
import xml.etree.ElementTree as ET
from pathlib import Path

xml, wallpaper_dir = sys.argv[1], Path(sys.argv[2])
entries = ET.parse(xml).getroot().findall("wallpaper")
if not entries:
    raise SystemExit(f"{xml}: no wallpapers")
for entry in entries:
    filename = entry.findtext("filename")
    if not filename:
        raise SystemExit(f"{xml}: a wallpaper has no filename")
    path = Path(filename)
    if not path.is_file() and not (wallpaper_dir / path.name).is_file():
        raise SystemExit(f"{xml}: missing {filename}")
if not any(wallpaper_dir.iterdir()):
    raise SystemExit(f"{wallpaper_dir}: no wallpapers")
PY
fi

# The distribution wallpaper packages would put Fedora and GNOME galleries
# back into Settings, so the image must not contain them.
if command -v rpm >/dev/null 2>&1; then
    if rpm -qa | grep -Eq '^(desktop-backgrounds-gnome|fedora-workstation-backgrounds|gnome-backgrounds|f[0-9]+-backgrounds)'; then
        fail "a Fedora or GNOME wallpaper package is still installed"
    fi
fi

[[ -s "$PIXMAP" ]] || fail "$PIXMAP is missing or empty"
[[ -s "$ASCII_ART" ]] || fail "$ASCII_ART is missing or empty"
# fastfetch prints this file as the card, so it has to look like the mark.
if [[ -s "$ASCII_ART" ]] && ! grep -q . "$ASCII_ART"; then
    fail "$ASCII_ART has no art in it"
fi
# `cherry shortcuts` pages this file; an empty one is a blank help screen.
if [[ ! -s "$KEYBINDS_FILE" ]]; then
    fail "$KEYBINDS_FILE is missing or empty"
elif ! grep -q 'Super' "$KEYBINDS_FILE"; then
    fail "$KEYBINDS_FILE has no shortcuts in it"
fi
# Each Cerasus app, plus the Flatpak apps Cerasus draws its own Surpa-style
# icons for, needs a 48x48 PNG: the icon name in the desktop entry has to
# resolve, or the dock shows a generic placeholder next to the others.
for icon in io.github.cerasus.ControlCentre io.github.cerasus.Material \
    io.github.cerasus.News io.github.cerasus.Tour \
    io.github.cerasus.Notes io.github.cerasus.Calculator \
    io.github.cerasus.Clocks io.github.cerasus.WebApps \
    io.github.kolunmi.Bazaar bazaar cerasus \
    org.mozilla.Thunderbird thunderbird \
    page.tesk.Refine io.github.benjamimgois.goverlay net.lutris.Lutris; do
    [[ -s "$ICONS_DIR/hicolor/48x48/apps/$icon.png" ]] \
        || fail "the $icon icon is missing"
done
# The splash is a theme of its own now: a missing theme file or frame list
# leaves the machine on a text console for the whole boot.
PLYMOUTH="${PLYMOUTH_DIR:-/usr/share/plymouth/themes}"

# The boot screen is the PS1 film, a script-plugin theme. Its frames are GPL-3.0
# art fetched at build time, so the install step is checked here too: a build
# that skipped it would ship a descriptor and no pictures.
PS1="$PLYMOUTH/cerasus-ps1"
[[ -r "$PS1/cerasus-ps1.plymouth" ]] || fail "the PS1 boot theme is missing"
[[ -r "$PS1/cerasus-ps1.script" ]] || fail "the PS1 boot script is missing"
[[ -r "$PS1/COPYING" ]] || fail "the PS1 boot theme has no GPL text next to it"
[[ -s "$PS1/frames/progress-0.png" && -s "$PS1/frames/progress-219.png" ]] \
    || fail "the PS1 boot frames are missing (install-ps1-theme.sh did not run)"
[[ -r "${LICENCE_DIR:-/usr/share/licenses}/cerasus-ps1/LICENSE" ]] \
    || fail "the PS1 boot theme licence is not installed under /usr/share/licenses"
GLIB_PLUGINS="${PLYMOUTH_PLUGIN_DIR:-/usr/lib64/plymouth}"
PLUGIN=""
for candidate in "$GLIB_PLUGINS/script.so" /usr/lib64/plymouth/script.so \
    /usr/lib/plymouth/script.so /usr/lib/*-linux-gnu*/plymouth/script.so; do
    [[ -e "$candidate" ]] && PLUGIN="$candidate" && break
done
[[ -n "$PLUGIN" ]] \
    || fail "the plymouth script plugin is not installed; the PS1 splash cannot load"

# The two-step splash stays installed as the fallback: selecting it with
# plymouth-set-default-theme has to give a working screen, not a black one.
SPLASH="$PLYMOUTH/cerasus"
[[ -r "$SPLASH/cerasus.plymouth" ]] || fail "the Cerasus splash theme is missing"
[[ -s "$SPLASH/watermark.png" ]] || fail "the splash watermark is missing"
for frame in 0001 0024 0048; do
    [[ -s "$SPLASH/animation-$frame.png" ]] \
        || fail "the splash spinner is missing frame $frame"
done
[[ -s "$SPLASH/progress-0060.png" ]] || fail "the splash progress ring is missing"
# The loader stops at the first missing frame, so a hole in the middle freezes
# the spinner instead of failing loudly.
for ((frame = 1; frame <= 48; frame++)); do
    [[ -s "$SPLASH/animation-$(printf '%04d' "$frame").png" ]] \
        || fail "the splash spinner has a hole at frame $frame"
done
for ((frame = 1; frame <= 60; frame++)); do
    [[ -s "$SPLASH/progress-$(printf '%04d' "$frame").png" ]] \
        || fail "the splash progress ring has a hole at frame $frame"
done
# plymouth-populate-initrd reads the theme name and requires <name>/<name>.plymouth
[[ -r "$PLYMOUTH/cerasus/cerasus.plymouth" ]] \
    || fail "the splash descriptor is not named after its directory"
[[ -r "${PLYMOUTHD_DEFAULTS:-/usr/share/plymouth/plymouthd.defaults}" ]] \
    && grep -q '^Theme=cerasus-ps1' "${PLYMOUTHD_DEFAULTS:-/usr/share/plymouth/plymouthd.defaults}" \
    || fail "plymouthd.defaults does not select the Cerasus PS1 splash"
# The spinner theme carries a copy of the same art: it is the fallback anyone
# can select with plymouth-set-default-theme without losing the boot screen.
[[ -r "$PLYMOUTH/spinner/spinner.plymouth" ]] || fail "the spinner backup theme is missing"
[[ -s "$PLYMOUTH/spinner/animation-0001.png" ]] \
    || fail "the spinner backup has no spinner frames"
[[ -r "${I18N_FILE:-/usr/share/cerasus/i18n.py}" ]] \
    || fail "the translation catalogue is missing"

# These entries are installed for their commands, not for the app grid.
for entry in qt6ct.desktop Helix.desktop; do
    file="/usr/share/applications/$entry"
    if [[ -f "$file" ]] && ! grep -qx 'NoDisplay=true' "$file"; then
        fail "$file is not hidden from the app grid"
    fi
done
# The desktop defaults name Inter and JetBrains Mono; if fontconfig cannot
# resolve them, every app silently falls back to another face.
for family in Inter "JetBrains Mono"; do
    matched="$(fc-match -f '%{family}' "$family" 2>/dev/null || true)"
    [[ "$matched" == "$family"* ]] \
        || warn "fontconfig has no $family (matched '${matched:-nothing}'); apps substitute it"
done

for file in "$APP" "$CENTRE" "$NEWS" "$TOUR" "$CALCULATOR" "$CLOCKS" \
    "$NOTES" "$WEBAPPS" "${I18N_FILE:-/usr/share/cerasus/i18n.py}" \
    /usr/share/cerasus/i18n_extra.py /usr/share/cerasus/i18n_extra_ru_uk.py \
    /usr/share/cerasus/i18n_extra_dialogs.py \
    /usr/share/cerasus/i18n_extra_dialogs_ru_uk.py; do
    [[ -x "$file" ]] || continue
    python3 -m py_compile "$file" || fail "$file does not compile"
done
for file in "$CLI" "$EGO" "$EPRO"; do
    [[ -x "$file" ]] || continue
    bash -n "$file" || fail "$file does not parse"
done

# The kit list is what `cherry kits` reads, and a line that is not three
# columns would quietly disappear from it.
if [[ -r "$KITS" ]]; then
    awk -F'\t' '!/^#/ && NF && NF != 3 { exit 1 }' "$KITS" \
        || fail "$KITS has a line that is not name, recipe and note"
else
    fail "$KITS is missing"
fi
for unit in cerasus-theme-setup.service cerasus-news.service \
    cerasus-session-refresh.service; do
    [[ -r "$UNIT_DIR/$unit" ]] || fail "$UNIT_DIR/$unit is missing"
done

# Release notes and the offline guide are read by the GTK4 apps; a broken file
# there is a blank window on first login.
python3 - "${NEWS_FILE:-/usr/share/cerasus/news.json}" <<'PY' || fail "news.json is not valid"
import json
import sys

with open(sys.argv[1], encoding="UTF-8") as handle:
    data = json.load(handle)
releases = data.get("releases")
if not isinstance(releases, list) or not releases:
    raise SystemExit(f"{sys.argv[1]}: no releases")
for release in releases:
    if not release.get("version") or not isinstance(release.get("items"), list):
        raise SystemExit(f"{sys.argv[1]}: a release is missing version or items")
PY
[[ -r "${GUIDE_FILE:-/usr/share/cerasus/help/guide.md}" ]] \
    || fail "the offline guide is missing"
for file in io.github.cerasus.Material.desktop io.github.cerasus.ControlCentre.desktop \
    io.github.cerasus.News.desktop io.github.cerasus.Tour.desktop \
    io.github.cerasus.Notes.desktop io.github.cerasus.Calculator.desktop \
    io.github.cerasus.Clocks.desktop io.github.cerasus.WebApps.desktop; do
    [[ -r "$DESKTOP_DIR/$file" ]] || fail "$DESKTOP_DIR/$file is missing"
done

if (( failures > 0 )); then
    printf 'error: %d desktop problem(s) found, failing the build\n' "$failures" >&2
    exit 1
fi

printf 'GNOME desktop, Arc theme and Cerasus tools verified (%d warning(s)).\n' "$warnings"
