# MangoWM and mangobar Debian packages (unofficial)

[![CI build](https://github.com/slav0nic/mangowm-debian/actions/workflows/build.yml/badge.svg?branch=main)](https://github.com/slav0nic/mangowm-debian/actions/workflows/build.yml)
[![Latest release](https://img.shields.io/github/v/release/slav0nic/mangowm-debian?display_name=tag)](https://github.com/slav0nic/mangowm-debian/releases)
[![Upstream MangoWM](https://img.shields.io/github/v/tag/mangowm/mango?sort=semver&label=upstream%20mango)](https://github.com/mangowm/mango/tags)
[![Upstream mangobar](https://img.shields.io/github/v/tag/mangowm/mangobar?sort=semver&label=upstream%20mangobar)](https://github.com/mangowm/mangobar/tags)

Unofficial Debian packages for [MangoWM](https://github.com/mangowm/mango)
and its status bar [mangobar](https://github.com/mangowm/mangobar) for Debian
`forky`/`sid` (amd64/arm64). Not affiliated with MangoWM or Debian; use at
your own risk.

## Packages

- `mangowm` (source package `mango`): compositor and tools (`mango`, `mmsg`,
  `mangonag`).
- `mangobar`: Wayland status bar for MangoWM (`mangobar`).

Debian 13 (trixie) is not supported (needs wlroots 0.20 / scenefx 0.5).

## Installation

Download the `.deb` files and `SHA256SUMS` from [Releases](../../releases),
then verify and install (replace `forky`/`amd64` with your release/arch):

```bash
sha256sum -c SHA256SUMS
sudo apt install ./mangowm_*.forky_amd64.deb
sudo apt install ./mangobar_*.forky_amd64.deb
```

Choose **Mango** in your display manager or run `mango`. Configs:
`/etc/mango/{config.conf,config.toml}` and `~/.config/mango/` (`config.conf`
wins); mangobar reads `~/.config/mangobar/{config.jsonc,style.css}`, see the
upstream wiki.

`xwayland` and `xdg-desktop-portal-{gtk,wlr}` are recommended for X11 and
screen capture; `fonts-nerd-symbols` is recommended for mangobar icons.

## Building locally

Requires Docker or Podman with network access:

```bash
./build.sh mango 0.19.22 1 forky sid
./build.sh mangobar 0.2.3 1 forky sid
```

Packages are written to `dist/<release>/`; packaging lives in
`mango/debian/` and `mangobar/debian/`. Use `DOCKER=podman ./build.sh ...`
for Podman.

## GitHub Actions

- `build.yml` — forky amd64 CI build for both projects.
- `release.yml` — publishes releases on `v<ver>-<build>` (mango) or
  `mangobar-v<ver>-<build>` (mangobar) tags, or manually with `project` and
  `version`.
- `check-upstream.yml` — checks both upstreams every 6 hours and dispatches
  `release.yml` for newer stable tags.

## License

Packaging: GPL-3.0-or-later (`LICENSE`). MangoWM and mangobar are
GPL-3.0-or-later; vendored `protocols/*.xml` are Expat (see each
`debian/copyright`).
