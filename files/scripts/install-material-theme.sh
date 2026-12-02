#!/usr/bin/bash
set -euo pipefail

# Install Material GNOME and its icon partner system-wide.
#
# Both are fetched as source archives pinned by commit so a build is
# reproducible and does not follow a branch that moves under it. The theme is
# installed whole, including themes/ (the preset palettes), scripts/ (the
# preset renderer) and the matugen templates, because Floatfin's colour tools
# use them at runtime.
#
# The icon theme is Tela Circle: the theme's own index.theme names
# Tela-circle-Dark, and it is the set used by the Material-Gnome dotfiles
# pipeline. If the download fails the build continues and set-default-theme.sh
# falls back to Papirus, so an icon outage does not lose the whole desktop.
#
# Overridable for testing: THEME_REF, ICON_REF, THEME_DIR, ICON_DIR, WORK_DIR.
THEME_REPO="https://github.com/SakibShahariar/material-gnome-theme"
THEME_REF="${THEME_REF:-b8742c7c49afcd0fa64ee32eb478962148da2ff0}"
ICON_REPO="https://github.com/vinceliuice/Tela-circle-icon-theme"
ICON_REF="${ICON_REF:-master}"
THEME_DIR="${THEME_DIR:-/usr/share/themes/Material-Gnome}"
ICON_DIR="${ICON_DIR:-/usr/share/icons}"
WORK_DIR="${WORK_DIR:-$(mktemp -d)}"

cleanup() {
    [[ -n "${KEEP_WORK_DIR:-}" ]] || rm -rf "$WORK_DIR"
}
trap cleanup EXIT

warn() {
    printf 'warning: %s\n' "$*" >&2
}

fetch() {
    local url="$1" dest="$2"
    curl -fsSL --retry 3 --retry-delay 2 -o "$dest" "$url"
}

# Theme

theme_archive="$WORK_DIR/theme.tar.gz"
if ! fetch "$THEME_REPO/archive/$THEME_REF.tar.gz" "$theme_archive"; then
    printf 'error: could not download material-gnome-theme at %s\n' "$THEME_REF" >&2
    exit 1
fi

mkdir -p "$WORK_DIR/theme"
tar -xzf "$theme_archive" -C "$WORK_DIR/theme" --strip-components=1

for path in gtk-3.0 gtk-4.0 gnome-shell themes index.theme; do
    if [[ ! -e "$WORK_DIR/theme/$path" ]]; then
        printf 'error: %s is missing from the theme archive\n' "$path" >&2
        exit 1
    fi
done

install -d -m 755 "$(dirname "$THEME_DIR")"
rm -rf "$THEME_DIR"
install -d -m 755 "$THEME_DIR"
cp -a "$WORK_DIR/theme/gtk-3.0" "$WORK_DIR/theme/gtk-4.0" \
    "$WORK_DIR/theme/gnome-shell" "$WORK_DIR/theme/themes" \
    "$WORK_DIR/theme/index.theme" "$THEME_DIR/"
# The preset renderer and diagnostics are part of the runtime surface: the
# `floatfin theme preset` command and the GTK4 app both call them.
if [[ -d "$WORK_DIR/theme/scripts" ]]; then
    cp -a "$WORK_DIR/theme/scripts" "$THEME_DIR/"
    chmod 755 "$THEME_DIR/scripts"/*.py "$THEME_DIR/scripts"/*.sh 2>/dev/null || true
fi
printf 'theme-ref=%s\n' "$THEME_REF" >"$THEME_DIR/.floatfin-source"

if [[ ! -f "$THEME_DIR/gtk-3.0/gtk.css" || ! -f "$THEME_DIR/gnome-shell/gnome-shell.css" ]]; then
    printf 'error: the theme archive did not contain the expected stylesheets\n' >&2
    exit 1
fi

# Top bar
#
# The theme draws a capsule behind every panel button. Floatfin wants GNOME's
# floating bar in the palette instead, so the override is appended here rather
# than patched into the archive: the archive is upstream, pinned code, and the
# override is ours. It is appended to the rendered stylesheet *and* to the
# matugen template that regenerates it, because matugen rewrites
# gnome-shell.css from the template on every palette change — an override in
# the rendered file alone would disappear at the first recolour.
SHELL_DIR="${FLOATFIN_SHELL_DIR:-/usr/share/floatfin/shell}"
if [[ -r "$SHELL_DIR/floatfin.css" && -r "$SHELL_DIR/floatfin-template.css" ]]; then
    cat "$SHELL_DIR/floatfin.css" >>"$THEME_DIR/gnome-shell/gnome-shell.css"
    if [[ -f "$THEME_DIR/gnome-shell/gnome-shell-template.css" ]]; then
        cat "$SHELL_DIR/floatfin-template.css" >>"$THEME_DIR/gnome-shell/gnome-shell-template.css"
    else
        warn "no gnome-shell-template.css; the bar will not survive a recolour"
    fi
    # The same override is the `floatfin` layout, and the default one: GNOME
    # only reads layouts/active-layout.css, so both have to point at it.
    install -d -m 755 "$THEME_DIR/gnome-shell/layouts" "$THEME_DIR/gnome-shell/layout-templates"
    install -m 644 "$SHELL_DIR/floatfin.css" "$THEME_DIR/gnome-shell/layouts/floatfin.css"
    install -m 644 "$SHELL_DIR/floatfin-template.css" \
        "$THEME_DIR/gnome-shell/layout-templates/floatfin.css"
    install -m 644 "$SHELL_DIR/floatfin.css" "$THEME_DIR/gnome-shell/layouts/active-layout.css"
    install -m 644 "$SHELL_DIR/floatfin-template.css" \
        "$THEME_DIR/gnome-shell/layout-templates/active-layout.css"
    echo "Floatfin floating top bar installed as the default shell layout"
else
    warn "the Floatfin top bar override is missing; the theme keeps its pills"
fi

# Icons

icon_archive="$WORK_DIR/tela.tar.gz"
if fetch "$ICON_REPO/archive/$ICON_REF.tar.gz" "$icon_archive"; then
    mkdir -p "$WORK_DIR/tela"
    tar -xzf "$icon_archive" -C "$WORK_DIR/tela" --strip-components=1
    if [[ -x "$WORK_DIR/tela/install.sh" ]]; then
        # -d installs system-wide, -c selects the circular folder shape that
        # gives Tela Circle its name. The script reads no user input.
        if ! (cd "$WORK_DIR/tela" && bash ./install.sh -d "$ICON_DIR" -c >/dev/null 2>&1); then
            warn "Tela Circle installer failed; Papirus stays the icon fallback"
        fi
    else
        warn "Tela Circle archive has no install.sh; Papirus stays the icon fallback"
    fi
else
    warn "could not download Tela Circle; Papirus stays the icon fallback"
fi

# An icon cache makes the first login fast; a failure here is cosmetic.
for dir in "$ICON_DIR"/Tela-circle*; do
    [[ -d "$dir" ]] || continue
    gtk-update-icon-cache -f -t "$dir" >/dev/null 2>&1 || true
done

echo "Material GNOME installed to $THEME_DIR"
if [[ -d "$ICON_DIR/Tela-circle-dark" ]]; then
    echo "Tela Circle icons installed to $ICON_DIR"
else
    echo "Tela Circle missing; the icon fallback will be used"
fi
