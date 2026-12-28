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

apt-get update

PACKAGES=(
  build-essential
  ca-certificates
  curl
  debhelper
  devscripts
  dpkg-dev
  fakeroot
  meson
  ninja-build
  pkgconf
  xz-utils
  libwlroots-0.20-dev
  libscenefx-0.5-dev
  libwayland-dev
  libwayland-bin
  wayland-protocols
  libxkbcommon-dev
  libinput-dev
  libdrm-dev
  libpcre2-dev
  libcjson-dev
  libpango1.0-dev
  libglib2.0-dev
  libcairo2-dev
  libpixman-1-dev
  libxcb1-dev
  libxcb-icccm4-dev
  libxcb-randr0-dev
  libgles-dev
  libegl-dev
)

apt-get install -y --no-install-recommends "${PACKAGES[@]}"

rm -rf /var/lib/apt/lists/*
