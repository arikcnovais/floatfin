#!/usr/bin/bash
set -euo pipefail

# Check the shell configuration at build time.
#
# This only parses files; it does not start a shell. Paths are overridable so
# CI can run the same checks against a checkout.
STARSHIP_CONFIG_FILE="${STARSHIP_CONFIG_FILE:-/etc/starship.toml}"
FASTFETCH_CONFIG_FILE="${FASTFETCH_CONFIG_FILE:-/etc/fastfetch/config.jsonc}"
ZSH_CONFIG_FILE="${ZSH_CONFIG_FILE:-/etc/zsh/floatblue.zsh}"
FISH_CONFIG_FILE="${FISH_CONFIG_FILE:-/etc/fish/conf.d/floatblue.fish}"
SHELL_SCRIPT="${SHELL_SCRIPT:-/etc/profile.d/floatblue-shell.sh}"
DEFAULT_SHELL_SCRIPT="${DEFAULT_SHELL_SCRIPT:-/usr/libexec/floatblue/set-default-shell}"
PROFILE_DIR="${PROFILE_DIR:-/etc/profile.d}"
BASH_COMPLETION_FILE="${BASH_COMPLETION_FILE:-/usr/share/bash-completion/completions/floatblue}"
FISH_DIRS="${FISH_DIRS:-/etc/fish /usr/share/fish}"
SHELLS_FILE="${SHELLS_FILE:-/etc/shells}"
USERADD_FILE="${USERADD_FILE:-/etc/default/useradd}"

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

# Prompt

if [[ ! -r "$STARSHIP_CONFIG_FILE" ]]; then
    fail "$STARSHIP_CONFIG_FILE is missing; the shells have no prompt"
else
    if ! python3 - "$STARSHIP_CONFIG_FILE" <<'PY'
import sys
import tomllib

path = sys.argv[1]
with open(path, "rb") as handle:
    config = tomllib.load(handle)
for key in ("format", "palette", "character"):
    if key not in config:
        raise SystemExit(f"{path}: {key} is missing")
if "character" in config and "success_symbol" not in config["character"]:
    raise SystemExit(f"{path}: character.success_symbol is missing")
PY
    then
        fail "$STARSHIP_CONFIG_FILE is not a usable Starship theme"
    fi
fi

# Login card

if [[ ! -e "$FASTFETCH_CONFIG_FILE" ]]; then
    fail "$FASTFETCH_CONFIG_FILE does not resolve; plain fastfetch would show the built-in card"
elif ! python3 - "$FASTFETCH_CONFIG_FILE" <<'PY'
import json
import re
import sys

path = sys.argv[1]
with open(path, encoding="UTF-8") as handle:
    text = re.sub(r"^\s*//.*$", "", handle.read(), flags=re.M)
config = json.loads(text)
for key in ("logo", "modules"):
    if key not in config:
        raise SystemExit(f"{path}: {key} is missing")
PY
then
    fail "$FASTFETCH_CONFIG_FILE is not valid JSONC"
fi

# Shell files

for file in "$SHELL_SCRIPT" "$PROFILE_DIR/floatblue-env.sh" \
    "$PROFILE_DIR/floatblue-greeting.sh" "$BASH_COMPLETION_FILE"; do
    if [[ ! -r "$file" ]]; then
        fail "$file is missing"
        continue
    fi
    bash -n "$file" || fail "$file does not parse"
done

if [[ ! -r "$ZSH_CONFIG_FILE" ]]; then
    fail "$ZSH_CONFIG_FILE is missing"
elif ! command -v zsh >/dev/null 2>&1; then
    warn "zsh is not installed; skipping the zsh syntax check"
elif ! zsh -n "$ZSH_CONFIG_FILE"; then
    fail "$ZSH_CONFIG_FILE does not parse"
fi

if [[ ! -r "$FISH_CONFIG_FILE" ]]; then
    fail "$FISH_CONFIG_FILE is missing"
elif ! command -v fish >/dev/null 2>&1; then
    fail "fish is missing; it is the login shell this image ships"
else
    # shellcheck disable=SC2086  # FISH_DIRS is a deliberate list of directories.
    while IFS= read -r file; do
        fish -n "$file" || fail "$file does not parse"
    done < <(find $FISH_DIRS -type f -name '*.fish' 2>/dev/null)
fi

# Default shell

if [[ ! -x "$DEFAULT_SHELL_SCRIPT" ]]; then
    fail "$DEFAULT_SHELL_SCRIPT is missing or not executable"
fi
if [[ -r "$USERADD_FILE" ]] && ! grep -q '^SHELL=/usr/bin/fish$' "$USERADD_FILE"; then
    fail "$USERADD_FILE does not start new accounts with fish"
fi
if ! grep -qx '/usr/bin/fish' "$SHELLS_FILE" 2>/dev/null; then
    fail "$SHELLS_FILE does not list /usr/bin/fish, so chsh would refuse it"
fi

# Starship may be missing on a channel where the COPR has no build yet.
if ! command -v starship >/dev/null 2>&1; then
    warn "starship is not installed; the shells use their built-in prompt"
fi
if ! command -v fastfetch >/dev/null 2>&1; then
    warn "fastfetch is not installed; the login card is skipped"
fi

if (( failures > 0 )); then
    printf 'error: %d shell configuration problem(s) found\n' "$failures" >&2
    exit 1
fi

printf 'Shell layer verified (%d warning(s)).\n' "$warnings"
