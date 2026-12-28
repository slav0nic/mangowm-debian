# MangoWM Debian packages (unofficial)

[![CI build](https://github.com/slav0nic/mangowm-debian/actions/workflows/build.yml/badge.svg?branch=main)](https://github.com/slav0nic/mangowm-debian/actions/workflows/build.yml)
[![Release](https://github.com/slav0nic/mangowm-debian/actions/workflows/release.yml/badge.svg)](https://github.com/slav0nic/mangowm-debian/actions/workflows/release.yml)
[![Latest release](https://img.shields.io/github/v/release/slav0nic/mangowm-debian?display_name=tag)](https://github.com/slav0nic/mangowm-debian/releases)
[![Upstream](https://img.shields.io/github/v/tag/mangowm/mango?sort=semver&label=upstream)](https://github.com/mangowm/mango/tags)

Unofficial Debian packaging for [MangoWM](https://github.com/mangowm/mango).
Not affiliated with MangoWM or Debian; use at your own risk.

## Packages

| Debian release | Codename | Architecture |
| --- | --- | --- |
| testing | forky | amd64, arm64 |
| unstable | sid | amd64, arm64 |

Current upstream version is shown by the Upstream badge above. Source package:
`mango`; binary package: `mangowm` (`/usr/bin/mango`, `/usr/bin/mmsg`,
`/usr/bin/mangonag`).

Debian 13 (trixie) is not supported (no wlroots 0.20 / scenefx 0.5).

## Installation

Download the `.deb` for your release from [Releases](../../releases) and
replace `forky`/`amd64` with your release and architecture:

```bash
sudo apt install ./mangowm_*.forky_amd64.deb
```

Then choose **Mango** in your display manager's session menu, or run `mango`
from a TTY.

Default configs are installed as conffiles in `/etc/mango/config.conf` and
`/etc/mango/config.toml`. User configs in `~/.config/mango/` take precedence;
`config.conf` wins over `config.toml` in the same directory.

`xwayland` and `xdg-desktop-portal-{gtk,wlr}` are recommended for X11 apps and
screen capture.

## Building locally

Requires Docker or Podman with network access:

```bash
./build.sh 0.19.22 1 forky sid
DOCKER=podman ./build.sh 0.19.22 1 forky sid
```

Packages are written to `dist/<release>/` (including `mangowm-dbgsym`).

## GitHub Actions

- `build.yml` — forky amd64 CI build against the latest upstream tag on
  PRs/pushes to `main`.
- `release.yml` — builds and publishes a GitHub Release with `.deb` files and
  `SHA256SUMS` on tag `v<version>` / `v<version>-<build>` or manually.
  Automatic releases build `amd64` and `arm64` for `forky` and `sid`;
  `arm64` uses native `ubuntu-24.04-arm` runners (requires a public repo).
- `check-upstream.yml` — checks for a newer upstream tag every 6 hours and
  dispatches `release.yml` if needed.

## License

Packaging: GPL-3.0-or-later (see `LICENSE`). MangoWM is GPL-3.0-or-later by
DreamMaoMao; vendored `protocols/*.xml` files are Expat-licensed (see
`debian/copyright`).
