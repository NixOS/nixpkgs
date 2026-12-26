"""Exercise tfsb, the native addon and tfsb-studio-service offline."""

import json
import os
from pathlib import Path
import selectors
import subprocess
import sys
import tempfile
import time
import xml.etree.ElementTree as ET

prefix = Path(sys.argv[1])
version = sys.argv[2]
node = sys.argv[3]
cli = prefix / "bin/tfsb"
service = prefix / "bin/tfsb-studio-service"
package = prefix / "lib/node_modules/@knowledge-forge-ai/theme-forge-stellar-burst"

FIXTURE = """schema_version = 1
id = "check"
filename = "check.svg"
[canvas]
width = 24
height = 24
view_box = "0 0 24 24"
[accessibility]
title = "Packaging smoke test"
title_id = "check-title"
description = "An original square fixture for the Nix packaging test."
description_id = "check-description"
[[elements]]
type = "path"
id = "box"
fill = "#336699"
d = "M2 2 H22 V22 H2 Z"
"""


def run(*args, expected=0):
    p = subprocess.run(
        [str(cli), *map(str, args)],
        input="",
        text=True,
        capture_output=True,
        timeout=60,
    )
    assert p.returncode == expected, (p.returncode, p.stdout, p.stderr)
    return p


def make_project(root):
    assets = root / ".tfsb/assets"
    assets.mkdir(parents=True)
    (root / ".tfsb/project.toml").write_text(
        'schema_version = 1\nname = "Nixpkgs smoke test"\n[build]\ndirectory = "generated"\n'
    )
    fixture = assets / "check.toml"
    fixture.write_text(FIXTURE)
    return fixture


# CLI: deterministic SVG build, and invalid input must not damage prior output.
assert version in run("--version").stdout
assert "build" in run("--help").stdout
with tempfile.TemporaryDirectory() as td:
    root = Path(td)
    fixture = make_project(root)
    run("build", "--root", root)
    output = root / "generated/check.svg"
    first = output.read_bytes()
    svg = ET.fromstring(first)
    ns = "{http://www.w3.org/2000/svg}"
    assert svg.tag == ns + "svg" and svg.attrib["viewBox"] == "0 0 24 24"
    assert svg.find(ns + "path").attrib["fill"] == "#336699"
    run("build", "--root", root)
    assert output.read_bytes() == first, "compilation was not deterministic"
    fixture.write_text('schema_version = 1\nid = "check"\n')
    failure = run("build", "--root", root, expected=1)
    assert "SCHEMA_" in failure.stderr
    assert output.read_bytes() == first, "invalid input changed prior output"
print("Burst: version, help, deterministic SVG and invalid input passed")

# Native addon: the source-built addon for this platform loads and self-tests.
module = package / "dist/directory-snapshot-native.js"
probe = """import {pathToFileURL} from 'node:url';
const mod = await import(pathToFileURL(process.argv[1]).href);
const result = mod.loadDirectorySnapshotNative();
if (!result.ok) throw new Error(JSON.stringify(result));
console.log(result.artifact);"""
p = subprocess.run(
    [node, "--input-type=module", "-e", probe, str(module)],
    input="",
    text=True,
    capture_output=True,
    timeout=60,
)
assert p.returncode == 0, (p.stdout, p.stderr)
artifact = p.stdout.strip()
prebuilds = package / "native/directory-snapshot/prebuilds"
assert sorted(d.name for d in prebuilds.iterdir()) == [artifact], list(prebuilds.iterdir())
print(f"Burst: native addon {artifact} loaded and passed its self-test")

# Studio service: JSON-RPC initialize, read a project, shut down cleanly.
with tempfile.TemporaryDirectory() as td:
    work = Path(td)
    project = work / "project"
    make_project(project)
    pending = bytearray()
    proc = subprocess.Popen(
        [str(service)],
        cwd=work,
        stdin=subprocess.PIPE,
        stdout=subprocess.PIPE,
        stderr=subprocess.DEVNULL,
    )
    sel = selectors.DefaultSelector()
    sel.register(proc.stdout, selectors.EVENT_READ)

    def send(method, params, ident=None):
        message = {"jsonrpc": "2.0", "method": method, "params": params}
        if ident is not None:
            message["id"] = ident
        proc.stdin.write((json.dumps(message) + "\n").encode())
        proc.stdin.flush()

    def receive(ident, timeout=30):
        deadline = time.monotonic() + timeout
        while True:
            while b"\n" in pending:
                frame, _, rest = pending.partition(b"\n")
                pending[:] = rest
                message = json.loads(frame)
                if message.get("id") == ident:
                    assert "error" not in message, message
                    return message["result"]
            remaining = deadline - time.monotonic()
            assert remaining > 0 and sel.select(remaining), f"{ident}: timed out"
            chunk = os.read(proc.stdout.fileno(), 65536)
            assert chunk, f"{ident}: service closed stdout"
            pending.extend(chunk)

    try:
        send(
            "initialize",
            {
                "protocol": "tfsb.studio",
                "minVersion": "1.0",
                "maxVersion": "1.0",
                "client": {"name": "nixpkgs-smoke-test", "version": "1"},
                "capabilities": {"progress": False, "cancellation": True},
            },
            "init",
        )
        init = receive("init")
        assert init["protocol"] == "tfsb.studio" and init["selectedVersion"] == "1.0"
        assert init["server"]["version"] == version
        nonce = init["sessionNonce"]
        send("initialized", {"sessionNonce": nonce})
        send("project.open", {"sessionNonce": nonce, "path": str(project)}, "open")
        handle = receive("open")["projectHandle"]
        send(
            "asset.list",
            {
                "sessionNonce": nonce,
                "scope": {"kind": "project", "projectHandle": handle},
                "pageSize": 64,
            },
            "list",
        )
        items = receive("list")["page"]["items"]
        assert any(item.get("assetId") == "check" for item in items), items
        send("shutdown", {"sessionNonce": nonce}, "shutdown")
        assert receive("shutdown") is None
        send("exit", {})
        proc.stdin.close()
        assert proc.wait(timeout=30) == 0
    finally:
        sel.close()
        if proc.poll() is None:
            proc.kill()
            proc.wait(timeout=10)
        proc.stdout.close()
print("Burst: tfsb-studio-service initialize, project.open, asset.list and shutdown passed")
