#!/usr/bin/env bash
# Build a Floatblue image locally with BlueBuild + Podman.
#
# Usage:
#   ./build-image.sh [--unsigned] [recipe.yml]
#
# With no recipe, the stable image is built. Recipes live in recipes/.
#
# --unsigned builds with --no-sign for development: the result boots and runs,
# but nothing proves where it came from, so this script refuses to push one.
# Published images are always signed by CI.

set -euo pipefail

usage() {
    cat <<'EOF'
Usage: ./build-image.sh [--unsigned] [recipe.yml]

  recipe.yml   BlueBuild recipe to build (default: recipes/floatblue-stable.yml)
  --unsigned   Build without signing, for a local test only; pushing is refused

Examples:
  ./build-image.sh
  ./build-image.sh recipes/floatblue-latest.yml
  ./build-image.sh --unsigned recipes/floatblue-stable.yml
  BUILD_DRIVER=docker ./build-image.sh

Environment:
  BUILD_DRIVER        Build driver to use (default: podman)
  BB_SKIP_VALIDATION  Set to 1 to skip recipe schema validation
EOF
}

unsigned=0
recipe=""

for argument in "$@"; do
    case "$argument" in
        -h | --help)
            usage
            exit 0
            ;;
        --unsigned)
            unsigned=1
            ;;
        -*)
            printf 'error: unknown option: %s\n' "$argument" >&2
            usage >&2
            exit 1
            ;;
        *)
            [[ -z "$recipe" ]] || {
                printf 'error: only one recipe at a time\n' >&2
                exit 1
            }
            recipe="$argument"
            ;;
    esac
done

recipe="${recipe:-recipes/floatblue-stable.yml}"

if [[ ! -f "$recipe" ]]; then
    echo "error: recipe not found: $recipe" >&2
    echo "available recipes:" >&2
    find recipes -maxdepth 1 -type f -name '*.yml' -printf '  %p\n' | sort >&2
    exit 1
fi

if ! command -v bluebuild >/dev/null 2>&1; then
    cat >&2 <<'EOF'
error: the bluebuild CLI is not installed.

Install it with:
  cargo install bluebuild
or use the GitHub Actions workflows in .github/workflows/.
EOF
    exit 1
fi

driver="${BUILD_DRIVER:-podman}"
if ! command -v "$driver" >/dev/null 2>&1; then
    echo "error: build driver '$driver' is not installed" >&2
    exit 1
fi

sign_args=()
if (( unsigned )); then
    if [[ ${BB_BUILD_PUSH:-0} == 1 ]]; then
        echo "error: --unsigned cannot push; drop it for a published image" >&2
        exit 1
    fi
    sign_args+=(--no-sign)
    printf 'Building unsigned: this image is for this machine only. Never publish it.\n' >&2
fi

if [[ ${BB_SKIP_VALIDATION:-0} == 1 ]]; then
    exec bluebuild build --build-driver="$driver" --skip-validation \
        "${sign_args[@]}" "$recipe"
fi

exec bluebuild build --build-driver="$driver" "${sign_args[@]}" "$recipe"
