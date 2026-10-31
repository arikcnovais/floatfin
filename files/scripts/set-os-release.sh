#!/usr/bin/bash
set -euo pipefail

# Rewrites /usr/lib/os-release so Floatfin identifies itself everywhere:
# Settings/About equivalents, the live installer, fastfetch, Cockpit,
# DEFAULT_HOSTNAME and the boot experience.
#
# The Fedora release is preserved from the base image, so this file keeps
# working when a channel moves to a newer Fedora. The channel name is inferred
# from VERSION_ID:
#
#   44 -> stable
#   45 -> latest
#
# An older base falls back to stable, so the file keeps working on a 43 build.
#
# Overridable via the environment for testing or for an out-of-tree build:
# IMAGE_NAME, IMAGE_ID, IMAGE_HOSTNAME, RELEASE_TYPE, IMAGE_HOME_URL,
# IMAGE_DOCUMENTATION_URL, IMAGE_SUPPORT_URL, IMAGE_BUG_REPORT_URL,
# OUT_OS_RELEASE and BASE_OS_RELEASE.

BASE_OS_RELEASE="${BASE_OS_RELEASE:-/etc/os-release}"
OUT_OS_RELEASE="${OUT_OS_RELEASE:-/usr/lib/os-release}"

get_kv() {
    local key="$1"
    grep "^${key}=" "$BASE_OS_RELEASE" | head -1 | cut -d= -f2- | tr -d '"' || true
    return 0
}

BASE_ID_LIKE="$(get_kv ID_LIKE)"
BASE_VERSION_ID="$(get_kv VERSION_ID)"
BASE_VERSION_CODENAME="$(get_kv VERSION_CODENAME)"
BASE_SUPPORT_END="$(get_kv SUPPORT_END)"

IMAGE_NAME="${IMAGE_NAME:-Floatfin}"
IMAGE_ID="${IMAGE_ID:-floatfin}"
IMAGE_HOSTNAME="${IMAGE_HOSTNAME:-floatfin}"

if [[ -z "${RELEASE_TYPE:-}" ]]; then
    case "$BASE_VERSION_ID" in
        44) RELEASE_TYPE=stable ;;
        45) RELEASE_TYPE=latest ;;
        *)  RELEASE_TYPE=stable ;;
    esac
fi

IMAGE_HOME_URL="${IMAGE_HOME_URL:-https://github.com/arikcnovais/floatfin}"
IMAGE_DOCUMENTATION_URL="${IMAGE_DOCUMENTATION_URL:-https://github.com/arikcnovais/floatfin#readme}"
IMAGE_SUPPORT_URL="${IMAGE_SUPPORT_URL:-https://github.com/arikcnovais/floatfin/issues}"
IMAGE_BUG_REPORT_URL="${IMAGE_BUG_REPORT_URL:-https://github.com/arikcnovais/floatfin/issues}"

# Floatfin build stamp: <channel>-<fedora>.YYYYMMDD.1
VERSION="${RELEASE_TYPE}-${BASE_VERSION_ID}.$(date -u +%Y%m%d).1"

{
    printf 'NAME="%s"\n' "$IMAGE_NAME"
    printf 'VERSION="%s (%s)"\n' "$VERSION" "$RELEASE_TYPE"
    printf 'RELEASE_TYPE=%s\n' "$RELEASE_TYPE"
    printf 'ID=%s\n' "$IMAGE_ID"
    printf 'ID_LIKE="%s"\n' "${BASE_ID_LIKE:-fedora}"
    printf 'VERSION_ID=%s\n' "$BASE_VERSION_ID"
    if [[ -n "$BASE_VERSION_CODENAME" ]]; then
        printf 'VERSION_CODENAME="%s"\n' "$BASE_VERSION_CODENAME"
    fi
    printf 'PRETTY_NAME="%s"\n' "$IMAGE_NAME"
    printf 'ANSI_COLOR="0;38;2;56;189;248"\n'
    printf 'LOGO=floatfin\n'
    printf 'CPE_NAME="cpe:/o:%s:%s:%s"\n' "$IMAGE_ID" "$IMAGE_ID" "$BASE_VERSION_ID"
    printf 'DEFAULT_HOSTNAME="%s"\n' "$IMAGE_HOSTNAME"
    printf 'HOME_URL="%s"\n' "$IMAGE_HOME_URL"
    printf 'DOCUMENTATION_URL="%s"\n' "$IMAGE_DOCUMENTATION_URL"
    printf 'SUPPORT_URL="%s"\n' "$IMAGE_SUPPORT_URL"
    printf 'BUG_REPORT_URL="%s"\n' "$IMAGE_BUG_REPORT_URL"
    if [[ -n "$BASE_SUPPORT_END" ]]; then
        printf 'SUPPORT_END=%s\n' "$BASE_SUPPORT_END"
    fi
    printf 'VARIANT="%s"\n' "$IMAGE_NAME"
    printf 'VARIANT_ID="%s"\n' "$IMAGE_ID"
} > "$OUT_OS_RELEASE"

printf 'Floatfin release %s (%s)\n' "$BASE_VERSION_ID" "$RELEASE_TYPE" > /etc/system-release

echo "Wrote $OUT_OS_RELEASE: $IMAGE_NAME ($IMAGE_ID), channel $RELEASE_TYPE, Fedora $BASE_VERSION_ID"
