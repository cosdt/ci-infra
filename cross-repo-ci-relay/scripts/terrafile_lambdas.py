#!/usr/bin/env python3

import argparse
import hashlib
import json
import os
import pathlib
import string
import sys
import urllib.error
import urllib.request

import yaml


def cli_args():
    parser = argparse.ArgumentParser(
        description="Download relay release assets using a Terrafile description.",
        formatter_class=argparse.ArgumentDefaultsHelpFormatter,
    )
    parser.add_argument("-t", "--terrafile", help="location of terrafile", default="Terrafile")
    parser.add_argument("-m", "--modules", help="location of modules", default=".release-assets")
    return parser.parse_args()


def github_request(url, token=None, accept=None):
    headers = {"User-Agent": "cross-repo-ci-relay-terrafile"}
    if token:
        headers["Authorization"] = f"Bearer {token}"
    if accept:
        headers["Accept"] = accept
    return urllib.request.Request(url, headers=headers)


def expand_value(value):
    if isinstance(value, str):
        return string.Template(value).safe_substitute(os.environ)
    if isinstance(value, list):
        return [expand_value(item) for item in value]
    if isinstance(value, dict):
        return {key: expand_value(item) for key, item in value.items()}
    return value


def load_release(repo, tag, token):
    if tag == "latest":
        release_url = f"https://api.github.com/repos/{repo}/releases/latest"
    else:
        release_url = f"https://api.github.com/repos/{repo}/releases/tags/{tag}"
    with urllib.request.urlopen(
        github_request(release_url, token=token, accept="application/vnd.github+json")
    ) as response:
        return json.load(response)


def download_asset(asset_meta, token, target_path):
    target_path.parent.mkdir(parents=True, exist_ok=True)
    with urllib.request.urlopen(
        github_request(asset_meta["url"], token=token, accept="application/octet-stream")
    ) as response, target_path.open("wb") as output_file:
        output_file.write(response.read())


def main():
    args = cli_args()
    token = os.environ.get("GITHUB_TOKEN") or os.environ.get("GH_TOKEN")
    modules_dir = pathlib.Path(args.modules)
    modules_dir.mkdir(parents=True, exist_ok=True)

    with open(args.terrafile, encoding="utf-8") as terrafile:
        terrafile_spec = yaml.load(terrafile, Loader=yaml.SafeLoader)

    versions = []

    for name, raw_spec in terrafile_spec.items():
        spec = expand_value(raw_spec)
        source = spec.get("source")
        tag = spec.get("tag")
        assets = []

        if spec.get("asset"):
            assets.append(spec["asset"])
        if spec.get("assets"):
            assets.extend(spec["assets"])

        asset_folder = spec.get("asset-folder")
        asset_folders = spec.get("asset-folders") or ([] if asset_folder is None else [asset_folder])
        target_name = spec.get("target-name")

        if not source or not tag:
            print(f"{name}: source and tag are required", file=sys.stderr)
            return 1
        if not assets:
            print(f"{name}: at least one asset is required", file=sys.stderr)
            return 1
        if not asset_folders:
            print(f"{name}: asset-folders is required", file=sys.stderr)
            return 1

        try:
            release = load_release(source, tag, token)
        except urllib.error.HTTPError as error:
            print(f"Failed to load release metadata for {source}@{tag}: {error}", file=sys.stderr)
            return 1

        release_assets = {asset["name"]: asset for asset in release.get("assets", [])}
        versions.append(f"{name}:")
        versions.append(f"\trelease-source: \"{source}\"")
        versions.append(f"\trelease-tag: \"{tag}\"")

        for asset_name in assets:
            asset_meta = release_assets.get(asset_name)
            if asset_meta is None:
                print(
                    f"Release asset '{asset_name}' was not found on {source}@{tag}",
                    file=sys.stderr,
                )
                return 1

            tmp_asset_path = modules_dir / "TMP_ASSET"
            try:
                download_asset(asset_meta, token, tmp_asset_path)
            except urllib.error.HTTPError as error:
                print(f"Failed to download asset '{asset_name}': {error}", file=sys.stderr)
                return 1

            asset_hash = hashlib.md5(tmp_asset_path.read_bytes()).hexdigest()
            versions.append(f"\t{asset_name}: \"{asset_hash}\"")

            for asset_folder in asset_folders:
                output_name = target_name or asset_name
                target_path = pathlib.Path(asset_folder) / output_name
                target_path.parent.mkdir(parents=True, exist_ok=True)
                target_path.write_bytes(tmp_asset_path.read_bytes())

            tmp_asset_path.unlink(missing_ok=True)

    (modules_dir / "VERSIONS").write_text("\n".join(versions) + "\n", encoding="utf-8")
    return 0


if __name__ == '__main__':
    raise SystemExit(main())
