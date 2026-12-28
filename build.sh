#!/usr/bin/env bash
# Build MangoWM .deb packages for one or more Debian releases using Docker
# (or Podman).  Results are copied to ./dist/<dist>/.
#
# Usage: ./build.sh mango_version [build_version] [dist ...]
# Example: ./build.sh 0.19.22 1 forky sid
#
# Environment:
#   DOCKER  container engine command (default: docker; may include options,
#           e.g. DOCKER="podman --root /tmp/podman-root --runroot /tmp/podman-run")
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
MANGO_VERSION="${1:?usage: ./build.sh mango_version [build_version] [dist ...]}"
BUILD_VERSION="${2:-1}"
if [ "$#" -gt 2 ]; then
  shift 2
  DISTS=("$@")
else
  DISTS=(forky sid)
fi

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
  echo "=== Building mangowm ${MANGO_VERSION}-${BUILD_VERSION}~${dist} ==="
  image="mangowm-deb:${MANGO_VERSION}-${BUILD_VERSION}-${dist}"
  "${ENGINE[@]}" build \
    -f Dockerfile \
    --build-arg "DEBIAN_DIST=${dist}" \
    --build-arg "MANGO_VERSION=${MANGO_VERSION}" \
    --build-arg "BUILD_VERSION=${BUILD_VERSION}" \
    -t "$image" .
  cid="$("${ENGINE[@]}" create "$image" /bin/true)"
  mkdir -p "dist/${dist}"
  rm -f "dist/${dist}"/*.deb "dist/${dist}"/*.ddeb
  "${ENGINE[@]}" cp "${cid}:/out/." "dist/${dist}/"
  "${ENGINE[@]}" rm "$cid" >/dev/null
  cid=""
done

echo "=== Done. Packages:"
find dist -maxdepth 2 -type f \( -name '*.deb' -o -name '*.ddeb' \) | sort
