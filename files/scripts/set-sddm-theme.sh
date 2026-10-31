#!/usr/bin/bash
set -euo pipefail

# Set the Sway greeter wallpaper.
#
# Fedora's SDDM theme reads its background from theme.conf. SDDM 0.21 has no
# global setting for it, so this changes only that key. Run it after sddm and
# sway-config-fedora are installed.
#
# Overridable: SDDM_THEME_DIR, SDDM_WALLPAPER, SDDM_CONF_DIR.

THEME_DIR="${SDDM_THEME_DIR:-/usr/share/sddm/themes/03-sway-fedora}"
THEME_NAME="$(basename "$THEME_DIR")"
THEME_CONF="$THEME_DIR/theme.conf"
WALLPAPER="${SDDM_WALLPAPER:-/usr/share/backgrounds/floatfin/pexels-udatommo-34346989.jpg}"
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

# Pin the theme so the background and the theme stay together.
mkdir -p "$CONF_DIR"
cat >"$CONF_FILE" <<EOF
# Floatfin: Fedora's Sway greeter theme, with the Floatfin background set in
# /usr/share/sddm/themes/$THEME_NAME/theme.conf by the image build.
[Theme]
Current=$THEME_NAME
EOF

printf 'Greeter theme %s now uses %s\n' "$THEME_NAME" "$WALLPAPER"
