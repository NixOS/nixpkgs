#!/usr/bin/env nix-shell
#!nix-shell -i python3 -p nix nix-prefetch-github 'python3.withPackages (ps: [ ps.requests ])'

import fcntl
import json
import os
from pathlib import Path
import re
import subprocess
import sys
import requests

USAGE = """Usage: {0} [ | plugin-name ]

eg.
  {0}
  {0} dprint-plugin-json"""

FILE_PATH = Path(os.path.realpath(__file__))
REPO_ROOT = FILE_PATH.parents[5]
PLUGINS_JSON = FILE_PATH.parent / "plugins.json"
INFO_URL = "https://plugins.dprint.dev/info.json"
FAKE_HASH = "sha256-AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA="

pname = sys.argv[1] if len(sys.argv) > 1 else os.environ.get("UPDATE_NIX_PNAME", "")

if "-help" in sys.argv:
    print(USAGE.format(FILE_PATH.name))
    exit(0)


def load_plugins():
    return json.loads(PLUGINS_JSON.read_text())


def save_plugins(plugins):
    PLUGINS_JSON.write_text(json.dumps(plugins, indent=2, sort_keys=True) + "\n")


def match_pname(entry, plugins):
    for candidate in (entry["name"], entry.get("displayName", "")):
        matched = candidate.replace("/", "-")
        if matched in plugins:
            return matched

    repo_url = entry.get("repoUrl", "").rstrip("/")
    for matched, p in plugins.items():
        if repo_url == f"https://github.com/{p.get('owner')}/{p.get('repo')}":
            return matched

    return None


def get_update_url(plugin_url):
    url = "-".join(plugin_url.split("-")[:-1])
    names = url.split("/")[3:]
    if len(names) == 1:
        names.insert(0, "dprint")
    return "https://plugins.dprint.dev/" + "/".join(names) + "/latest.json"


def get_hashes(owner, repo, version):
    for rev in (version, f"v{version}"):
        print(f"Prefetching {owner}/{repo} at {rev}")
        try:
            res = subprocess.check_output(
                ["nix-prefetch-github", owner, repo, "--rev", rev],
                stderr=subprocess.DEVNULL,
            )
            src_data = json.loads(res)
            return src_data["rev"], src_data["hash"]
        except subprocess.CalledProcessError:
            continue

    print(f"Failed to fetch {owner}/{repo} at {version} and v{version}")
    return None, None


def get_cargo_hash(pname, plugins):
    print(f"Building {pname} to get cargoHash...")
    plugins[pname]["cargoHash"] = FAKE_HASH
    save_plugins(plugins)

    try:
        subprocess.check_output(
            ["nix-build", "-A", f"dprint-plugins.{pname}.cargoDeps", "--no-out-link"],
            cwd=REPO_ROOT,
            stderr=subprocess.STDOUT,
            text=True,
        )
        print(f"Wait, {pname} succeeded with fake hash?")
        return FAKE_HASH
    except subprocess.CalledProcessError as e:
        m = re.search(r"got:\s+(sha256-[a-zA-Z0-9+/=]+)", e.output)
        if m:
            print(f"Found cargoHash for {pname}: {m.group(1)}")
            return m.group(1)
        print(f"Build failed for {pname} and no cargoHash found in output:\n{e.output}")
        return None


def update_plugin(plugins, pname, e):
    if "repoUrl" not in e:
        print(f"Skipping {pname} (no repoUrl, cannot build from source)")
        return True

    p = plugins.get(pname, {})
    if p.get("version") == e["version"] and p.get("cargoHash"):
        print(f"Skipping {pname} (already at {e['version']})")
        return True

    owner, repo = e["repoUrl"].rstrip("/").split("/")[-2:]

    rev, src_hash = get_hashes(owner, repo, e["version"])
    if not rev:
        return False

    prev = plugins.get(pname, {})
    p = {
        "owner": owner,
        "repo": repo,
        "rev": rev,
        "hash": src_hash,
        "version": e["version"],
        "updateUrl": get_update_url(e["url"]),
        "description": e["description"].rstrip("."),
        "initConfig": {
            "configKey": e.get("configKey", ""),
            "configExcludes": e.get("configExcludes", []),
            "fileExtensions": e.get("fileExtensions", []),
        },
    }
    plugins[pname] = p

    c_hash = get_cargo_hash(pname, plugins)
    if c_hash:
        p["cargoHash"] = c_hash
        return True

    if prev is None:
        plugins.pop(pname, None)
    else:
        plugins[pname] = prev
    print(f"WARNING: Could not fetch cargoHash for {pname}. Source build broken.")
    return False


def update_plugin_by_name(name):
    if name.endswith(".nix"):
        name = Path(name[:-4]).name

    latest = requests.get(INFO_URL).json()["latest"]

    with open(FILE_PATH, "r") as lock_file:
        fcntl.flock(lock_file, fcntl.LOCK_EX)
        plugins = load_plugins()
        if name not in plugins:
            print(f"plugin {name} not found in plugins.json")
            exit(1)

        e = next(
            (x for x in latest if match_pname(x, {name: plugins[name]}) == name), None
        )
        if e is None:
            print(f"plugin {name} not found in dprint info.json")
            exit(1)

        ok = update_plugin(plugins, name, e)
        save_plugins(plugins)
        if not ok:
            exit(1)


def update_plugins():
    plugins = load_plugins()
    latest = requests.get(INFO_URL).json()["latest"]

    for e in latest:
        matched = match_pname(e, plugins)
        if matched:
            update_plugin(plugins, matched, e)

    save_plugins(plugins)


if pname != "":
    update_plugin_by_name(pname)
else:
    update_plugins()
