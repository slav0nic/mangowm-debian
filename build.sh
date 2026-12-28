#!/usr/bin/env bash
# Build Debian .deb packages for one of the MangoWM projects using Docker
# (or Podman).  Results are copied to ./dist/<dist>/.
#
# Usage: ./build.sh PROJECT VERSION [BUILD_VERSION] [DIST ...]
# Projects: mango (binary package mangowm), mangobar
# Example: ./build.sh mango 0.19.22 1 forky sid
#          ./build.sh mangobar 0.2.3 1 forky
#
# Environment:
#   DOCKER  container engine command (default: docker; may include options,
#           e.g. DOCKER="podman --root /tmp/podman-root --runroot /tmp/podman-run")
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT="${1:?usage: ./build.sh PROJECT VERSION [BUILD_VERSION] [DIST ...]}"
VERSION="${2:?usage: ./build.sh PROJECT VERSION [BUILD_VERSION] [DIST ...]}"
BUILD_VERSION="${3:-1}"
if [ "$#" -gt 3 ]; then
  shift 3
  DISTS=("$@")
else
  DISTS=(forky sid)
fi

case "$PROJECT" in
  mango)
    PACKAGE=mangowm
    ;;
  mangobar)
    PACKAGE=mangobar
    ;;
  *)
    echo "error: unsupported project '${PROJECT}' (supported: mango, mangobar)" >&2
    exit 1
    ;;
esac

cd "$REPO_DIR"

read -r -a ENGINE <<< "${DOCKER:-docker}"
if ! command -v "${ENGINE[0]}" >/dev/null 2>&1; then
  echo "error: container engine '${ENGINE[0]}' not found (set DOCKER=podman?)" >&2
  exit 1
fi

cid=""
cleanup() {
  if [ -n "$cid" ]; then
    "${ENGINE[@]}" rm -f "$cid" >/dev/null 2>&1 || true
  fi
}
trap cleanup EXIT

for dist in "${DISTS[@]}"; do
  case "$dist" in
    forky|sid)
      ;;
    *)
      echo "error: unsupported Debian release '${dist}' (supported: forky, sid)" >&2
      exit 1
      ;;
  esac
done

for dist in "${DISTS[@]}"; do
  echo "=== Building ${PROJECT} (${PACKAGE}) ${VERSION}-${BUILD_VERSION}~${dist} ==="
  image="mangowm-deb:${PROJECT}-${VERSION}-${BUILD_VERSION}-${dist}"
  "${ENGINE[@]}" build \
    -f Dockerfile \
    --build-arg "PROJECT=${PROJECT}" \
    --build-arg "DEBIAN_DIST=${dist}" \
    --build-arg "VERSION=${VERSION}" \
    --build-arg "BUILD_VERSION=${BUILD_VERSION}" \
    -t "$image" .
  cid="$("${ENGINE[@]}" create "$image" /bin/true)"
  mkdir -p "dist/${dist}"
  rm -f "dist/${dist}/${PACKAGE}_"*.deb \
        "dist/${dist}/${PACKAGE}-dbgsym_"*.deb \
        "dist/${dist}/${PACKAGE}-dbgsym_"*.ddeb
  "${ENGINE[@]}" cp "${cid}:/out/." "dist/${dist}/"
  "${ENGINE[@]}" rm "$cid" >/dev/null
  cid=""
done

echo "=== Done. Packages:"
find dist -maxdepth 2 -type f \( -name '*.deb' -o -name '*.ddeb' \) | sort
