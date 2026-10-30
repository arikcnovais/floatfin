#!/usr/bin/bash
set -euo pipefail

# The Sway greeter wallpaper.
#
# Fedora Sway logs in through SDDM, and sway-config-fedora ships the
# "03-sway-fedora" theme with it. That theme paints its background from the
# `background=` key in its own theme.conf — there is no global sddm.conf
# setting for it in SDDM 0.21 — so this script rewrites just that key and
# leaves the rest of the file (and the theme's QML) untouched.
#
# It runs from overrides.yml, after the packages are installed: sddm and
# sway-config-fedora are dnf installs, and anything written before them would
# be replaced by the package payload.
#
# Overridable for a dry run: SDDM_THEME_DIR, SDDM_WALLPAPER, SDDM_CONF_DIR.

THEME_DIR="${SDDM_THEME_DIR:-/usr/share/sddm/themes/03-sway-fedora}"
THEME_NAME="$(basename "$THEME_DIR")"
THEME_CONF="$THEME_DIR/theme.conf"
WALLPAPER="${SDDM_WALLPAPER:-/usr/share/backgrounds/floatfin/riolu-on-vacation-drawn-by-nullma.png}"
CONF_DIR="${SDDM_CONF_DIR:-/etc/sddm.conf.d}"
CONF_FILE="$CONF_DIR/10-floatfin-theme.conf"

if [[ ! -f "$WALLPAPER" ]]; then
    printf 'error: greeter wallpaper is missing: %s\n' "$WALLPAPER" >&2
    exit 1
fi

if [[ ! -d "$THEME_DIR" ]]; then
    printf 'warning: %s is missing; the greeter keeps the Fedora background\n' "$THEME_DIR" >&2
    exit 0
fi

if [[ ! -f "$THEME_CONF" ]]; then
    printf '[General]\n' >"$THEME_CONF"
fi

if grep -q '^background=' "$THEME_CONF"; then
    sed -i "s|^background=.*|background=$WALLPAPER|" "$THEME_CONF"
else
    printf 'background=%s\n' "$WALLPAPER" >>"$THEME_CONF"
fi

# Pin the theme explicitly. Fedora selects it from a vendor drop-in; naming it
# here keeps the background and the theme that owns it from drifting apart.
mkdir -p "$CONF_DIR"
cat >"$CONF_FILE" <<EOF
# Floatfin: Fedora's Sway greeter theme, with the Floatfin background set in
# /usr/share/sddm/themes/$THEME_NAME/theme.conf by the image build.
[Theme]
Current=$THEME_NAME
EOF

printf 'Greeter theme %s now uses %s\n' "$THEME_NAME" "$WALLPAPER"
