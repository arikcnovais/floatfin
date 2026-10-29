#!/usr/bin/env bash

# Usage:
#   ./download-iso.sh [IMAGE_NAME] [IMAGE_TAG]
#
#   IMAGE_NAME  floatfin (default), floatite, floatfin-silverblue
#   IMAGE_TAG   gts (default), stable, latest, budgie or macbook
#
# Generates an offline ISO locally with the build-container-installer image.
# The source registry can be overridden with IMAGE_REPO (default: the GitHub
# owner of this checkout, or arikcnovais when that cannot be detected).

set -euo pipefail

usage() {
    cat <<'EOF'
Usage: ./download-iso.sh [IMAGE_NAME] [IMAGE_TAG]

  IMAGE_NAME   image to package (default: floatfin)
  IMAGE_TAG    image tag (default: gts):
                 stable   Bluefin-based main edition
                 budgie   experimental Budgie edition
                 macbook  Budgie-based MacBook 2012-2017 edition
                 gts, latest, or a floatite / floatfin-silverblue tag

Environment:
  IMAGE_REPO   registry namespace, e.g. ghcr.io/arikcnovais
  OUTPUT_DIR   output directory (default: ./output)
  VARIANT      installer variant (default: Silverblue)

Examples:
  ./download-iso.sh floatfin stable
  ./download-iso.sh floatfin budgie
  ./download-iso.sh floatfin macbook
EOF
}

if [[ ${1:-} == "-h" || ${1:-} == "--help" ]]; then
    usage
    exit 0
fi

if ! command -v podman >/dev/null 2>&1; then
    echo "error: podman is required" >&2
    exit 1
fi

IMAGE_NAME=${1:-floatfin}
IMAGE_TAG=${2:-gts}
OUTPUT_DIR=${OUTPUT_DIR:-./output}
VARIANT=${VARIANT:-Silverblue}

if [[ -z ${IMAGE_REPO:-} ]]; then
    origin=$(git config --get remote.origin.url 2>/dev/null || true)
    if [[ -n ${GITHUB_REPOSITORY:-} ]]; then
        IMAGE_REPO="ghcr.io/${GITHUB_REPOSITORY%%/*}"
    elif [[ $origin =~ github\.com[:/]([^/]+)/ ]]; then
        IMAGE_REPO="ghcr.io/${BASH_REMATCH[1]}"
    else
        IMAGE_REPO="ghcr.io/arikcnovais"
    fi
fi

echo "Creating an ISO for ${IMAGE_REPO}/${IMAGE_NAME}:${IMAGE_TAG}"
mkdir -p "$OUTPUT_DIR"
OUTPUT_ABS=$(realpath "$OUTPUT_DIR")
rm -f "$OUTPUT_DIR/deploy.iso" "$OUTPUT_DIR/deploy.iso-CHECKSUM"

podman_cmd=(podman)
if [[ ${EUID:-$(id -u)} -ne 0 ]]; then
    podman_cmd=(sudo podman)
fi

if ! "${podman_cmd[@]}" run --rm --privileged \
    --volume "${OUTPUT_ABS}:/build-container-installer/build" \
    --pull=always \
    ghcr.io/jasonn3/build-container-installer:latest \
    IMAGE_REPO="$IMAGE_REPO" \
    IMAGE_NAME="$IMAGE_NAME" \
    IMAGE_TAG="$IMAGE_TAG" \
    VARIANT="$VARIANT"; then
    echo "error: ISO build failed" >&2
    exit 1
fi

BASENAME="${IMAGE_NAME}-${IMAGE_TAG}-$(date +"%Y%m%d")"
if [[ ${EUID:-$(id -u)} -ne 0 ]]; then
    owner="${SUDO_USER:-$(id -un)}"
    sudo chown "$owner" "$OUTPUT_DIR"/*
fi
mv "$OUTPUT_DIR/deploy.iso" "$OUTPUT_DIR/${BASENAME}.iso"
mv "$OUTPUT_DIR/deploy.iso-CHECKSUM" "$OUTPUT_DIR/${BASENAME}.iso-CHECKSUM"
echo "ISO ready: ${OUTPUT_DIR}/${BASENAME}.iso (+ CHECKSUM)"
