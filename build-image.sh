#!/usr/bin/env bash
# Build a Floatfin image locally with BlueBuild + Podman.
#
# Usage:
#   ./build-image.sh [recipe.yml]
#
# With no recipe, the gts image is built. Recipes live in recipes/.

set -euo pipefail

if [[ ${1:-} == "-h" || ${1:-} == "--help" ]]; then
    cat <<'EOF'
Usage: ./build-image.sh [recipe.yml]

  recipe.yml   BlueBuild recipe to build (default: recipes/floatfin-gts.yml)

Examples:
  ./build-image.sh
  ./build-image.sh recipes/floatfin-latest.yml
  BUILD_DRIVER=docker ./build-image.sh recipes/floatite.yml

Environment:
  BUILD_DRIVER        Build driver to use (default: podman)
  BB_SKIP_VALIDATION  Set to 1 to skip recipe schema validation
EOF
    exit 0
fi

recipe="${1:-recipes/floatfin-gts.yml}"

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

exec bluebuild build --build-driver="$driver" "$recipe"
