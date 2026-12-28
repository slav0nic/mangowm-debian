#!/bin/bash
# Install build dependencies inside a Debian container for a project
# (mango or mangobar).  Only forky (testing) and sid (unstable) are supported.
set -euo pipefail

export DEBIAN_FRONTEND=noninteractive
DIST="${DEBIAN_DIST:-$(. /etc/os-release && echo "${VERSION_CODENAME:-}")}"
PROJECT="${1:-${PROJECT:-mango}}"

case "$DIST" in
  forky|sid)
    ;;
  *)
    echo "error: unsupported Debian release '${DIST}' (supported: forky, sid)" >&2
    exit 1
    ;;
esac

case "$PROJECT" in
  mango|mangobar)
    ;;
  *)
    echo "error: unsupported project '${PROJECT}' (supported: mango, mangobar)" >&2
    exit 1
    ;;
esac

CONTROL_FILE="${CONTROL_FILE:-/usr/local/lib/mangowm-build/${PROJECT}/debian/control}"
if [ ! -f "$CONTROL_FILE" ]; then
  echo "error: build-dependency control file not found: $CONTROL_FILE" >&2
  exit 1
fi

# tools needed by the build script itself, not listed in Build-Depends
TOOLS=(build-essential ca-certificates curl devscripts equivs xz-utils)

apt-get update
apt-get install -y --no-install-recommends "${TOOLS[@]}"

workdir="$(mktemp -d)"
trap 'rm -rf "$workdir"' EXIT
cd "$workdir"
mk-build-deps \
  --install \
  --remove \
  --tool "apt-get -y --no-install-recommends" \
  "$CONTROL_FILE"

rm -rf /var/lib/apt/lists/*
