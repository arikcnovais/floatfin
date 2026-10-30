#!/usr/bin/env bash

# Usage:
#   ./download-iso.sh [IMAGE_TAG] [OUTPUT_DIR]
#
#   IMAGE_TAG   gts (default), stable or latest
#
# Generates a live installer ISO locally from an already published Floatfin
# image. This uses the archived build-container-installer image, which is still
# convenient for a quick local ISO; the GitHub Actions workflow in
# .github/workflows/build-iso.yml is the supported way to produce release ISOs
# (it uses titanoboa and the real Floatfin payload).

set -euo pipefail

usage() {
    cat <<'EOF'
Usage: ./download-iso.sh [IMAGE_TAG]

  IMAGE_TAG    image channel (default: gts):
                 gts      Fedora 43, slow and conservative
                 stable   Fedora 44, the recommended channel
                 latest   Fedora 44, newest image build

Environment:
  IMAGE_REPO   registry namespace (default: ghcr.io/arikcnovais)
  OUTPUT_DIR   output directory (default: ./output)
  VARIANT      Fedora variant used for the installer branding
               (default: Sericea, the Sway Atomic variant)

Examples:
  ./download-iso.sh
  ./download-iso.sh stable
  IMAGE_TAG=latest ./download-iso.sh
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

IMAGE_NAME=floatfin
IMAGE_TAG=${1:-gts}
OUTPUT_DIR=${OUTPUT_DIR:-./output}
VARIANT=${VARIANT:-Sericea}

case "$IMAGE_TAG" in
    gts | stable | latest) ;;
    *)
        echo "error: unknown channel '$IMAGE_TAG' (expected gts, stable or latest)" >&2
        exit 1
        ;;
esac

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

echo "Creating a Floatfin ISO for ${IMAGE_REPO}/${IMAGE_NAME}:${IMAGE_TAG}"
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
