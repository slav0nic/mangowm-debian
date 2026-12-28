#!/bin/bash
# Runs inside the Debian container (see Dockerfile): fetches the upstream
# MangoWM release tarball, drops debian/ into it and builds the binary .deb.
set -euo pipefail

DIST="${DEBIAN_DIST:-$(. /etc/os-release && echo "${VERSION_CODENAME:-}")}"
MANGO_VERSION="${MANGO_VERSION:?MANGO_VERSION is required}"
BUILD_VERSION="${BUILD_VERSION:-1}"
MAINTAINER_NAME="${MAINTAINER_NAME:-MangoWM Debian Maintainers}"
MAINTAINER_EMAIL="${MAINTAINER_EMAIL:-mangowm-debian@users.noreply.github.com}"
DEBIAN_DIR="${MANGO_DEBIAN_DIR:-/usr/local/lib/mangowm-build/debian}"
OUT_DIR="${OUT_DIR:-/out}"
BUILD_ROOT="${BUILD_ROOT:-/tmp/mangowm-build}"

case "$DIST" in
  forky|sid)
    ;;
  *)
    echo "error: unsupported Debian release '${DIST}' (supported: forky, sid)" >&2
    exit 1
    ;;
esac

rm -rf "$BUILD_ROOT"
mkdir -p "$BUILD_ROOT" "$OUT_DIR"
cd "$BUILD_ROOT"

echo ">>> fetching MangoWM ${MANGO_VERSION}"
curl -fsSL "https://github.com/mangowm/mango/archive/refs/tags/${MANGO_VERSION}.tar.gz" \
  -o "mango_${MANGO_VERSION}.orig.tar.gz"
tar -xzf "mango_${MANGO_VERSION}.orig.tar.gz"

SRC_DIR="mango-${MANGO_VERSION}"
if [ ! -d "$SRC_DIR" ]; then
  echo "error: expected source directory $SRC_DIR not found" >&2
  exit 1
fi

cp -a "$DEBIAN_DIR" "$SRC_DIR/debian"
chmod +x "$SRC_DIR/debian/rules"

# The source package is named "mango" to match the upstream tarball; the
# binary package is "mangowm".
FULL_VERSION="${MANGO_VERSION}-${BUILD_VERSION}~${DIST}"
cat > "$SRC_DIR/debian/changelog" <<EOF
mango (${FULL_VERSION}) ${DIST}; urgency=medium

  * Unofficial Debian package of MangoWM ${MANGO_VERSION}.

 -- ${MAINTAINER_NAME} <${MAINTAINER_EMAIL}>  $(date -R)
EOF

cd "$SRC_DIR"
echo ">>> building mangowm ${FULL_VERSION}"
dpkg-buildpackage -us -uc -b

shopt -s nullglob
artifacts=(../mangowm_*.deb ../mangowm-dbgsym_*.deb ../mangowm-dbgsym_*.ddeb)
if [ "${#artifacts[@]}" -eq 0 ]; then
  echo "error: no .deb files produced" >&2
  exit 1
fi
cp "${artifacts[@]}" "$OUT_DIR/"
echo ">>> produced packages:"
ls -l "$OUT_DIR"
