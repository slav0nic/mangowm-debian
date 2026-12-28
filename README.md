# MangoWM and mangobar Debian packages (unofficial)

[![CI build](https://github.com/slav0nic/mangowm-debian/actions/workflows/build.yml/badge.svg?branch=main)](https://github.com/slav0nic/mangowm-debian/actions/workflows/build.yml)
[![Release](https://github.com/slav0nic/mangowm-debian/actions/workflows/release.yml/badge.svg)](https://github.com/slav0nic/mangowm-debian/actions/workflows/release.yml)
[![Latest release](https://img.shields.io/github/v/release/slav0nic/mangowm-debian?display_name=tag)](https://github.com/slav0nic/mangowm-debian/releases)
[![Upstream MangoWM](https://img.shields.io/github/v/tag/mangowm/mango?sort=semver&label=upstream%20mango)](https://github.com/mangowm/mango/tags)
[![Upstream mangobar](https://img.shields.io/github/v/tag/mangowm/mangobar?sort=semver&label=upstream%20mangobar)](https://github.com/mangowm/mangobar/tags)

Unofficial Debian packaging for [MangoWM](https://github.com/mangowm/mango)
and its official status bar
[mangobar](https://github.com/mangowm/mangobar).
Not affiliated with MangoWM or Debian; use at your own risk.

## Packages

| Debian release | Codename | Architecture |
| --- | --- | --- |
| testing | forky | amd64, arm64 |
| unstable | sid | amd64, arm64 |

Both projects are packaged from their upstream sources:

- **MangoWM** — source package `mango`, binary package `mangowm`
  (`/usr/bin/mango`, `/usr/bin/mmsg`, `/usr/bin/mangonag`).
- **mangobar** — source and binary package `mangobar`
  (`/usr/bin/mangobar`).

Current upstream versions are shown by the badges above.

Debian 13 (trixie) is not supported (no wlroots 0.20 / scenefx 0.5).

## Installation

Download the `.deb` for your release from [Releases](../../releases) plus
`SHA256SUMS`, verify the checksums, and replace `forky`/`amd64` with your
release and architecture:

```bash
sha256sum -c SHA256SUMS
sudo apt install ./mangowm_*.forky_amd64.deb
sudo apt install ./mangobar_*.forky_amd64.deb
```

Then choose **Mango** in your display manager's session menu, or run `mango`
from a TTY. `mangobar` can be started from the compositor's config or your
session startup.

Default MangoWM configs are installed as conffiles in
`/etc/mango/config.conf` and `/etc/mango/config.toml`. User configs in
`~/.config/mango/` take precedence; `config.conf` wins over `config.toml` in
the same directory. mangobar reads `~/.config/mangobar/config.jsonc` and
`~/.config/mangobar/style.css`; see the upstream wiki for its configuration.

`xwayland` and `xdg-desktop-portal-{gtk,wlr}` are recommended for X11 apps and
screen capture. `fonts-nerd-symbols` is suggested for mangobar's icons and
symbols.

## Building locally

Requires Docker or Podman with network access:

```bash
./build.sh mango 0.19.22 1 forky sid
./build.sh mangobar 0.2.3 1 forky sid
DOCKER=podman ./build.sh mango 0.19.22 1 forky sid
```

Packages are written to `dist/<release>/` (including `-dbgsym` packages).
Debian packaging for each project lives in `mango/debian/` and
`mangobar/debian/`.

## GitHub Actions

- `build.yml` — forky amd64 CI build of both projects against the latest
  upstream tags on PRs/pushes to `main`.
- `release.yml` — builds and publishes a GitHub Release with `.deb` files,
  `SHA256SUMS` and a generated description listing the downloaded packages.
  MangoWM uses tags `v<version>` / `v<version>-<build>`; mangobar uses
  `mangobar-v<version>-<build>`. Manual runs take `project`, `version`,
  `build_version` and `architectures`. Automatic releases build `amd64` and
  `arm64` for `forky` and `sid`; `arm64` uses native `ubuntu-24.04-arm`
  runners (requires a public repo).
- `check-upstream.yml` — checks both upstream projects every 6 hours and
  dispatches `release.yml` with `project=mango` or `project=mangobar` when a
  newer stable tag appears.

## License

Packaging: GPL-3.0-or-later (see `LICENSE`). MangoWM and mangobar are
GPL-3.0-or-later by DreamMaoMao; vendored `protocols/*.xml` files are
Expat-licensed (see each project's `debian/copyright`).
