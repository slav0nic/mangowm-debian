#!/bin/bash
# Install build dependencies inside a Debian container.
# Only forky (testing) and sid (unstable) are supported: they provide
# wlroots 0.20 and scenefx 0.5.
set -euo pipefail

export DEBIAN_FRONTEND=noninteractive
DIST="${DEBIAN_DIST:-$(. /etc/os-release && echo "${VERSION_CODENAME:-}")}"

case "$DIST" in
  forky|sid)
    ;;
  *)
    echo "error: unsupported Debian release '${DIST}' (supported: forky, sid)" >&2
    exit 1
    ;;
esac

CONTROL_FILE="${CONTROL_FILE:-/usr/local/lib/mangowm-build/debian/control}"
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
