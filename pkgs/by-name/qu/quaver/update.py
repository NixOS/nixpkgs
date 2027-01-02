#!/usr/bin/env nix-shell
#!nix-shell -i python3 -p 'python3.withPackages (ps: [ ps.dnfile ])' common-updater-scripts nix

import argparse
import json
import os
import re
import subprocess
import sys
import tempfile
import urllib.request
import xml.etree.ElementTree as ET
from pathlib import Path

import dnfile

def output(*command):
    return subprocess.check_output(command, text=True).strip()

def run(*command):
    subprocess.run(command, check=True, stdout=sys.stderr)

def evaluate(attr):
    return json.loads(output('nix-instantiate', '--eval', '--strict', '--json', '-A', attr))

def download(url):
    headers = {'User-Agent': 'nixpkgs-quaver-updater'}
    if url.startswith('https://api.github.com/') and os.environ.get('GITHUB_TOKEN'):
        headers['Authorization'] = f'Bearer {os.environ['GITHUB_TOKEN']}'
    with urllib.request.urlopen(urllib.request.Request(url, headers=headers), timeout=60) as response:
        return response.read()

def github(path):
    return json.loads(download(f'https://api.github.com/repos/{path}'))

# Read MonoGame.Framework.dll to find version and rev:
# Example of AssemblyInformationVersionAttribute is 3.8.0.1641+46652b8315e688f9d38c8e0fbce83026d310a686
def monogame_version(path):
    with dnfile.dnPE(str(path)) as assembly:
        definition = assembly.net.mdtables.Assembly.rows[0]
        version = '.'.join(
            str(getattr(definition, field))
            for field in ('MajorVersion', 'MinorVersion', 'BuildNumber', 'RevisionNumber')
        )
        for attribute in assembly.net.mdtables.CustomAttribute.rows:
            if attribute.Parent.table.name != 'Assembly':
                continue
            constructor = attribute.Type.row
            cls = getattr(getattr(constructor, 'Class', None), 'row', None)
            if (
                cls is None
                or str(getattr(cls, 'TypeNamespace', '')) != 'System.Reflection'
                or str(getattr(cls, 'TypeName', ''))
                != 'AssemblyInformationalVersionAttribute'
            ):
                continue
            blob = attribute.Value.value
            if blob[:2] != b'\x01\x00':
                raise ValueError('Invalid MonoGame AssemblyInformationalVersion attribute')
            # ECMA-335 SerString: a compressed length followed by UTF-8 bytes.
            first = blob[2]
            if first < 0x80:
                size, start = first, 3
            elif first < 0xC0:
                size, start = ((first & 0x3F) << 8) | blob[3], 4
            elif first < 0xE0:
                size, start = ((first & 0x1F) << 24) | int.from_bytes(blob[3:6], 'big'), 6
            else:
                raise ValueError('Invalid MonoGame informational version string')
            informational = blob[start : start + size].decode('utf-8')
            match = re.fullmatch(r'[^+]+\+([0-9a-f]{40})', informational)
            if not match:
                raise ValueError(f'MonoGame informational version has no full source revision: {informational}')
            return version, match[1]
    raise ValueError('MonoGame DLL has no AssemblyInformationalVersion attribute')

# The version of cimgui is determined from the source code of the pinned version of ImGui.NET;
# see the update script of cimgui for how the rev is determined from the version.
def cimgui_version(source):
    project = ET.parse(source / 'Wobble/Wobble/Wobble.csproj')
    references = [node for node in project.iter('PackageReference') if node.get('Include') == 'ImGui.NET']
    if len(references) != 1:
        raise ValueError('Expected one ImGui.NET PackageReference in Wobble.csproj')
    version = references[0].get('Version') or references[0].findtext('Version')
    if not version or not re.fullmatch(r'\d+(?:\.\d+){2,3}', version):
        raise ValueError(f'Unsupported ImGui.NET version: {version}')
    # ImGui.NET's fourth version component is the managed binding revision.
    native_tag = 'v' + '.'.join(version.split('.')[:3])
    tree = github(f'ImGuiNET/ImGui.NET-nativebuild/git/trees/{native_tag}')['tree']
    entries = [entry for entry in tree if entry['path'] == 'cimgui' and entry['type'] == 'commit']
    if len(entries) != 1:
        raise ValueError(f'No cimgui submodule in native build {native_tag}')
    rev = entries[0]['sha']
    header = download(f'https://raw.githubusercontent.com/cimgui/cimgui/{rev}/cimgui.h').decode()
    match = re.search(r'^//based on imgui.h file version '([0-9]+(?:\.[0-9]+)*[a-z]?)'', header, re.MULTILINE)
    if not match:
        raise ValueError(f'Cannot determine the cimgui version for ImGui.NET {version}')
    return match[1], rev

def update_source(attr, version, rev, package_file):
    old_version = evaluate(f'{attr}.version')
    old_rev = evaluate(f'{attr}.src.rev')
    if version == old_version and rev == old_rev:
        return False
    # overrideAttrs retains the original package's meta.position.
    command = [
        'update-source-version',
        attr,
        version,
        '--ignore-same-version',
        f'--file={package_file}',
    ]
    if rev != old_rev:
        command.append(f'--rev={rev}')
    run(*command)
    return True

def merge_dependencies(*groups):
    merged = {}
    for group in groups:
        for package in group:
            key = (package['pname'].lower(), package['version'])
            if key in merged and merged[key]['hash'] != package['hash']:
                raise ValueError(f'Conflicting NuGet hashes for {key}')
            merged[key] = package
    return [merged[key] for key in sorted(merged)]

def write_dependencies(path, *groups):
    path.write_text(json.dumps(merge_dependencies(*groups), indent=2) + '\n')

def fetch_dependencies(attr, path):
    script = output('nix-build', '--no-out-link', '-A', f'{attr}.fetch-deps')
    run(script, str(path))
    return json.loads(path.read_text())

def main():
    parser = argparse.ArgumentParser(description='Update Quaver and its pinned dependencies')
    parser.add_argument('tag', nargs='?', help='release tag (default: latest stable release)')
    parser.add_argument('--force', action='store_true', help='refresh NuGet dependencies even when pins are unchanged')
    args = parser.parse_args()
    os.environ.setdefault('NIXPKGS_ALLOW_UNFREE', '1')
    attr = os.environ.get('UPDATE_NIX_ATTR_PATH', 'quaver')
    tag = args.tag or github('Quaver/Quaver/releases/latest')['tag_name']
    match = re.fullmatch(r'v?(\d+(?:\.\d+){1,3}(?:[-+][0-9A-Za-z.-]+)?)', tag)
    if not match:
        raise ValueError(f'Unsupported Quaver release tag: {tag}')
    version = match[1]
    package_file = Path(evaluate(f'{attr}.meta.position').rsplit(':', 1)[0])
    deps_file = package_file.with_name('deps.json')
    originals = {path: path.read_bytes() for path in (package_file, deps_file)}
    sidecars = [Path(f'{package_file}.cmp')] + [Path(f'{name}.fetchlog') for name in (attr, f'{attr}.monogame', f'{attr}.cimgui')]
    saved_sidecars = {path: path.read_bytes() if path.exists() else None for path in sidecars}
    old_version = evaluate(f'{attr}.version')
    old_tag = evaluate(f'{attr}.src.tag')
    try:
        if old_tag != tag or old_version != version:
            # Upstream uses both bare numeric tags and tags prefixed with v.
            expression = '"v${finalAttrs.version}"' if tag.startswith('v') else 'finalAttrs.version'
            text, count = re.subn(
                r'(?m)^    tag = .*;$',
                f'    tag = {expression};',
                package_file.read_text(),
                count=1,
            )
            if count != 1:
                raise ValueError("Cannot locate Quaver's source tag expression")
            package_file.write_text(text)
            # A tag-prefix change can require a new hash without a version change.
            run(
                'update-source-version',
                attr,
                version,
                '--ignore-same-version',
                f'--file={package_file}',
            )
        source = Path(output('nix-build', '--no-out-link', '-A', f'{attr}.src'))
        mono_version, mono_rev = monogame_version(source / 'Wobble/MonoGame.Framework.dll')
        imgui_version, imgui_rev = cimgui_version(source)
        changed = update_source(f'{attr}.monogame', mono_version, mono_rev, package_file)
        changed |= update_source(f'{attr}.cimgui', imgui_version, imgui_rev, package_file)
        if old_tag == tag and old_version == version and not changed and not args.force:
            print('Quaver and its source pins are already up to date', file=sys.stderr)
            print('[]')
            return
        with tempfile.TemporaryDirectory(prefix='quaver-update-') as directory:
            directory = Path(directory)
            mono_deps = fetch_dependencies(f'{attr}.monogame', directory / 'monogame.json')
            # The game fetch-deps derivation builds MonoGame first. Make its new
            # dependencies available without dropping the game's existing ones.
            write_dependencies(deps_file, json.loads(originals[deps_file]), mono_deps)
            game_deps = fetch_dependencies(attr, directory / 'quaver.json')
            write_dependencies(deps_file, mono_deps, game_deps)
    except BaseException:
        for path, content in originals.items():
            path.write_bytes(content)
        raise
    finally:
        for path, content in saved_sidecars.items():
            if content is None:
                path.unlink(missing_ok=True)
            else:
                path.write_bytes(content)
    print(json.dumps([{
        'attrPath': attr,
        'oldVersion': old_version,
        'newVersion': version,
        'files': [str(package_file), str(deps_file)],
    }]))

if __name__ == '__main__':
    main()
