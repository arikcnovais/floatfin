#!/usr/bin/bash
set -euo pipefail

# Fail the build when the Sway session would not come up correctly.
#
# Three things are checked, in the order they break a desktop:
#
#   1. The configuration Fedora will actually load — /etc/sway/config plus the
#      config.d directories layered the way /usr/libexec/sway/layered-include
#      layers them (a file in /etc shadows the same name in /usr/share) — has
#      to pass `sway --validate`.
#   2. Every `exec` in the Floatfin drop-ins has to name a program that exists
#      in the image. A missing binary means a keybinding that silently does
#      nothing, which is impossible to see in a package list.
#   3. The Waybar configuration has to be valid JSONC.
#
# This is why the keybindings can be relied on: they are verified against the
# image that ships them, not against the machine that wrote them.

# Overridable for a dry run outside an image build.
SYS_CONFIG="${SYS_CONFIG:-/etc/sway/config}"
SYS_DROPIN_DIR="${SYS_DROPIN_DIR:-/etc/sway/config.d}"
VENDOR_DROPIN_DIR="${VENDOR_DROPIN_DIR:-/usr/share/sway/config.d}"
WAYBAR_CONFIG="${WAYBAR_CONFIG:-/etc/xdg/waybar/config.jsonc}"
WORK_DIR="$(mktemp -d)"
trap 'rm -rf "$WORK_DIR"' EXIT

failures=0
fail() {
    printf 'error: %s\n' "$*" >&2
    failures=$((failures + 1))
}

[[ -r "$SYS_CONFIG" ]] || { printf 'error: %s is missing\n' "$SYS_CONFIG" >&2; exit 1; }
[[ -d "$SYS_DROPIN_DIR" ]] || { printf 'error: %s is missing\n' "$SYS_DROPIN_DIR" >&2; exit 1; }

# ── 1. Merge the configuration exactly the way the session will ──────────────
declare -A dropins=()
for dir in "$VENDOR_DROPIN_DIR" "$SYS_DROPIN_DIR"; do
    for file in "$dir"/*.conf; do
        [[ -e "$file" ]] || continue
        dropins["$(basename "$file")"]="$file"
    done
done

merged="$WORK_DIR/sway.conf"
grep -v 'layered-include' "$SYS_CONFIG" >"$merged"
while IFS= read -r name; do
    printf "include '%s'\n" "${dropins[$name]}" >>"$merged"
done < <(printf '%s\n' "${!dropins[@]}" | sort)

printf 'Validating %d layered drop-ins\n' "${#dropins[@]}"
export XDG_RUNTIME_DIR="$WORK_DIR/runtime"
mkdir -p "$XDG_RUNTIME_DIR"
# A build container and a desktop both need the validator to stay off the
# real session: no Wayland display, no sway IPC, headless backend.
unset WAYLAND_DISPLAY SWAYSOCK DISPLAY
if ! validate_output="$(WLR_BACKENDS=headless WLR_RENDERER=pixman sway --validate -c "$merged" 2>&1)"; then
    printf '%s\n' "$validate_output" >&2
    fail 'sway --validate rejected the merged configuration'
elif printf '%s' "$validate_output" | grep -q 'Error(s) loading config'; then
    printf '%s\n' "$validate_output" >&2
    fail 'sway reported errors while loading the merged configuration'
fi

# ── 2. Every exec in a Floatfin binding must resolve ─────────────────────────
# Variables such as $term, $menu, $files and $browser are defined in the core
# drop-in; expand them the way Sway does before looking the program up.
variable() {
    sed -n "s/^set \\\$$1[[:space:]]*//p" "$SYS_DROPIN_DIR/00-floatfin.conf" 2>/dev/null | tail -n 1
}

check_exec() {
    local cmd="$1" bin

    [[ -z "$cmd" ]] && return 0

    if [[ "$cmd" == \$* ]]; then
        local var="${cmd%% *}" rest="${cmd#"${cmd%% *}"}"
        cmd="$(variable "${var#\$}")$rest"
    fi

    bin="${cmd%% *}"
    bin="${bin#\'}"
    bin="${bin%\'}"

    case "$bin" in
        '' | sh | bash | */sh | */bash) return 0 ;;
    esac

    if [[ "$bin" == /* ]]; then
        [[ -x "$bin" ]] || fail "keybinding runs $bin, which is not in the image"
    else
        command -v "$bin" >/dev/null 2>&1 \
            || fail "keybinding runs '$bin', which is not installed"
    fi
}

checked=0
for file in "$SYS_DROPIN_DIR"/*.conf; do
    [[ -e "$file" ]] || continue
    while IFS= read -r cmd; do
        check_exec "$cmd"
        checked=$((checked + 1))
    done < <(awk '$1 == "bindsym" { for (i = 2; i <= NF; i++) if ($i == "exec") { sub(/^.*exec[[:space:]]+/, ""); print; break } }' "$file")
done
printf 'Checked %d keybinding exec targets\n' "$checked"

# ── 3. Waybar must be valid JSONC ────────────────────────────────────────────
if [[ -r "$WAYBAR_CONFIG" ]]; then
    if ! python3 - "$WAYBAR_CONFIG" <<'PY'
import json
import re
import sys

path = sys.argv[1]
with open(path, encoding="UTF-8") as handle:
    text = re.sub(r"^\s*//.*$", "", handle.read(), flags=re.M)
config = json.loads(text)
for key in ("modules-left", "modules-center", "modules-right"):
    if key not in config:
        raise SystemExit(f"{path}: {key} is missing")
PY
    then
        fail "$WAYBAR_CONFIG is not valid JSONC"
    fi
else
    printf 'warning: %s is missing, skipping the Waybar check\n' "$WAYBAR_CONFIG" >&2
fi

if ((failures > 0)); then
    printf 'error: %d Sway/desktop problem(s) found, failing the build\n' "$failures" >&2
    exit 1
fi

printf 'Sway configuration, keybindings and Waybar config verified.\n'
