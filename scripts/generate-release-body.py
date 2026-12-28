#!/usr/bin/env python3
"""Generate a GitHub Release body from the downloaded .deb assets."""

import argparse
import re
import sys
from pathlib import Path

PROJECTS = {
    "mango": {
        "display_name": "MangoWM",
        "package": "mangowm",
        "upstream": "mangowm/mango",
    },
    "mangobar": {
        "display_name": "mangobar",
        "package": "mangobar",
        "upstream": "mangowm/mangobar",
    },
}

ASSET_RE = re.compile(
    r"^(?P<package>[a-z0-9][a-z0-9+.-]*)_"
    r"(?P<version>[^_]+)\.(?P<dist>[a-z]+)_(?P<arch>[a-z0-9]+)\.deb$"
)

DIST_ORDER = {"forky": 0, "sid": 1}
ARCH_ORDER = {"amd64": 0, "arm64": 1}


def collect_assets(assets_dir: Path, project: str, version: str, build: str):
    info = PROJECTS[project]
    expected_package = info["package"]
    expected_version = f"{version}-{build}"
    groups = {}

    for path in sorted(assets_dir.glob("*.deb")):
        match = ASSET_RE.match(path.name)
        if not match:
            raise SystemExit(f"error: cannot parse .deb asset name: {path.name}")
        package = match.group("package")
        asset_version = match.group("version")
        dist = match.group("dist")
        arch = match.group("arch")
        if package not in (expected_package, f"{expected_package}-dbgsym"):
            raise SystemExit(
                f"error: unexpected package {package!r} in {path.name} "
                f"for project {project!r}"
            )
        if asset_version != expected_version:
            raise SystemExit(
                f"error: unexpected version {asset_version!r} in {path.name} "
                f"(expected {expected_version!r})"
            )
        group = groups.setdefault((dist, arch), {})
        kind = "dbgsym" if package.endswith("-dbgsym") else "main"
        if kind in group:
            raise SystemExit(f"error: duplicate {kind} package for {dist}/{arch}")
        group[kind] = path.name

    if not groups:
        raise SystemExit(f"error: no .deb assets found in {assets_dir}")
    for (dist, arch), group in groups.items():
        if "main" not in group:
            raise SystemExit(f"error: missing main package for {dist}/{arch}")
    return groups


def asset_url(server_url: str, repository: str, tag: str, filename: str) -> str:
    return f"{server_url.rstrip('/')}/{repository}/releases/download/{tag}/{filename}"


def render_body(args, groups) -> str:
    info = PROJECTS[args.project]
    display_name = info["display_name"]
    upstream_url = f"{args.server_url.rstrip('/')}/{info['upstream']}"
    upstream_tag_url = f"{upstream_url}/releases/tag/{args.version}"
    expected_version = f"{args.version}-{args.build}"
    dists = sorted({dist for dist, _ in groups}, key=lambda d: (DIST_ORDER.get(d, 99), d))
    archs = sorted({arch for _, arch in groups}, key=lambda a: (ARCH_ORDER.get(a, 99), a))

    lines = [
        (
            f"Unofficial Debian packages for [{display_name}]({upstream_url}) "
            f"[{expected_version}]({upstream_tag_url}) "
            f"(Debian {', '.join(dists)}; {', '.join(archs)})."
        ),
        "",
        "## Packages",
        "",
    ]

    lines.append("| Debian | " + " | ".join(archs) + " |")
    lines.append("| --- | " + " | ".join("---" for _ in archs) + " |")
    for dist in dists:
        cells = []
        for arch in archs:
            group = groups.get((dist, arch))
            if not group:
                cells.append("—")
                continue
            main_url = asset_url(args.server_url, args.repo, args.tag, group["main"])
            cell = f"[deb]({main_url})"
            dbgsym_name = group.get("dbgsym")
            if dbgsym_name:
                dbgsym_url = asset_url(args.server_url, args.repo, args.tag, dbgsym_name)
                cell += f" · [dbgsym]({dbgsym_url})"
            cells.append(cell)
        lines.append(f"| {dist} | " + " | ".join(cells) + " |")
    lines.append("")

    example = groups.get(("forky", "amd64")) or next(iter(groups.values()))
    lines += [
        "## Install",
        "",
        "Download `SHA256SUMS` and the matching `.deb`, then:",
        "",
        "```bash",
        "sha256sum -c SHA256SUMS",
        f"sudo apt install ./{example['main']}",
        "```",
        "",
    ]
    return "\n".join(lines)


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--assets", type=Path, required=True)
    parser.add_argument("--project", choices=sorted(PROJECTS), required=True)
    parser.add_argument("--version", required=True)
    parser.add_argument("--build", required=True)
    parser.add_argument("--tag", required=True)
    parser.add_argument("--repo", required=True)
    parser.add_argument("--server-url", default="https://github.com")
    args = parser.parse_args()

    groups = collect_assets(args.assets, args.project, args.version, args.build)
    sys.stdout.write(render_body(args, groups))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
