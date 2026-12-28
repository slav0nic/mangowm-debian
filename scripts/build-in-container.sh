#!/bin/bash
# Runs inside the Debian container (see Dockerfile): fetches the upstream
# project release tarball, drops its debian/ directory into it and builds
# the binary .deb packages.
set -euo pipefail

PROJECT="${1:-mango}"
DIST="${DEBIAN_DIST:-$(. /etc/os-release && echo "${VERSION_CODENAME:-}")}"
VERSION="${VERSION:?VERSION is required}"
BUILD_VERSION="${BUILD_VERSION:-1}"
DEBIAN_DIR="${DEBIAN_DIR:-/usr/local/lib/mangowm-build/${PROJECT}/debian}"

case "$DIST" in
  forky|sid)
    ;;
  *)
    echo "error: unsupported Debian release '${DIST}' (supported: forky, sid)" >&2
    exit 1
    ;;
esac

case "$PROJECT" in
  mango)
    UPSTREAM_REPO="mangowm/mango"
    SOURCE_PACKAGE="mango"
    BINARY_PACKAGE="mangowm"
    DISPLAY_NAME="MangoWM"
    ;;
  mangobar)
    UPSTREAM_REPO="mangowm/mangobar"
    SOURCE_PACKAGE="mangobar"
    BINARY_PACKAGE="mangobar"
    DISPLAY_NAME="mangobar"
    ;;
  *)
    echo "error: unsupported project '${PROJECT}' (supported: mango, mangobar)" >&2
    exit 1
    ;;
esac

rm -rf /tmp/mango-deb-build
mkdir -p /tmp/mango-deb-build /out
cd /tmp/mango-deb-build

echo ">>> fetching ${DISPLAY_NAME} ${VERSION}"
curl -fsSL "https://github.com/${UPSTREAM_REPO}/archive/refs/tags/${VERSION}.tar.gz" \
  -o "${SOURCE_PACKAGE}_${VERSION}.orig.tar.gz"
tar -xzf "${SOURCE_PACKAGE}_${VERSION}.orig.tar.gz"

SRC_DIR="${SOURCE_PACKAGE}-${VERSION}"
if [ ! -d "$SRC_DIR" ]; then
  echo "error: expected source directory $SRC_DIR not found" >&2
  exit 1
fi

cp -a "$DEBIAN_DIR" "$SRC_DIR/debian"
chmod +x "$SRC_DIR/debian/rules"

FULL_VERSION="${VERSION}-${BUILD_VERSION}~${DIST}"
cat > "$SRC_DIR/debian/changelog" <<EOF
${SOURCE_PACKAGE} (${FULL_VERSION}) ${DIST}; urgency=medium

  * Unofficial Debian package of ${DISPLAY_NAME} ${VERSION}.

 -- MangoWM Debian Maintainers <mangowm-debian@users.noreply.github.com>  $(date -R)
EOF

cd "$SRC_DIR"
echo ">>> building ${BINARY_PACKAGE} ${FULL_VERSION}"
dpkg-buildpackage -us -uc -b

shopt -s nullglob
artifacts=(../${BINARY_PACKAGE}_*.deb ../${BINARY_PACKAGE}-dbgsym_*.deb ../${BINARY_PACKAGE}-dbgsym_*.ddeb)
if [ "${#artifacts[@]}" -eq 0 ]; then
  echo "error: no .deb files produced" >&2
  exit 1
fi
cp "${artifacts[@]}" /out/
echo ">>> produced packages:"
ls -l /out
