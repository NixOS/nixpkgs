"""Exercise the installed Loom CLI and batch interface offline."""

import hashlib
import json
from pathlib import Path
import subprocess
import sys
import tempfile

prefix = Path(sys.argv[1])
version = sys.argv[2]
cli = prefix / "bin/tfsl"
batch = prefix / "bin/tfsl-batch"
package = prefix / "lib/node_modules/@knowledge-forge-ai/theme-forge-stellar-loom"
fixture = package / "examples/amber-forge.theme.json"
catalog = package / "examples/loom-black-catalog.json"


def run(executable, *args, data=None, expected=0):
    p = subprocess.run(
        [str(executable), *map(str, args)],
        input=data or "",
        text=True,
        capture_output=True,
        timeout=60,
    )
    assert p.returncode == expected, (p.returncode, p.stdout, p.stderr)
    return p.stdout


assert version in run(cli, "--version")
assert "compile" in run(cli, "--help")
with tempfile.TemporaryDirectory() as td:
    work = Path(td)
    assert json.loads(run(cli, "validate", fixture, "--json"))["status"] == "success"
    outputs = []
    for name in ("first", "second"):
        dest = work / name
        status = json.loads(run(cli, "compile", fixture, "--out", dest, "--json"))
        css = (dest / "theme.css").read_bytes()
        assert b"--sl-color-accent:" in css
        assert hashlib.sha256(css).hexdigest() == status["outputDigest"]
        assert isinstance(json.loads((dest / "theme.descriptor.json").read_text()), dict)
        outputs.append(css)
    assert outputs[0] == outputs[1], "compilation was not deterministic"

    request = {
        "action": "compile",
        "uiRevision": 7,
        "specification": json.loads(fixture.read_text()),
    }
    result = json.loads(run(batch, data=json.dumps(request)))
    assert result["status"] == "success" and result["valid"] is True
    assert result["uiRevision"] == 7
    assert result["compiledCss"].encode() == outputs[0]

    # The catalog exchange verifies the installed executable files against
    # dist/catalog-build-evidence.json, so this also catches fixup changes.
    metadata = work / "package-metadata.json"
    metadata.write_text(
        json.dumps(
            {
                "name": "@fixture/nixpkgs-smoke",
                "version": "1.0.0",
                "description": "nixpkgs smoke test",
                "author": "nixpkgs",
            }
        )
    )
    packet_path = work / "candidate.packet.json"
    created = json.loads(
        run(
            cli,
            "exchange",
            "catalog-create",
            catalog,
            "--package",
            metadata,
            "--out",
            packet_path,
        )
    )
    assert created["status"] == "success" and created["candidateDigest"]
    packet = json.loads(packet_path.read_text())
    assert packet["producer"]["executableDigest"]
    verified = json.loads(run(cli, "exchange", "catalog-verify", packet_path))
    assert verified["valid"] and not verified["errors"]
    assert verified["candidateDigest"] == packet["candidateDigest"]
    packet["selectedAccent"] = "invalid-accent-override"
    tampered = work / "tampered.packet.json"
    tampered.write_text(json.dumps(packet))
    rejected = json.loads(run(cli, "exchange", "catalog-verify", tampered, expected=1))
    assert rejected.get("valid") is not True and rejected.get("status") != "success"

    bad = work / "invalid.json"
    bad.write_text("{}\n")
    assert json.loads(run(cli, "validate", bad, "--json", expected=1))["status"] == "error"
print("Loom: version, help, deterministic CSS, batch, catalog exchange and invalid input passed")
