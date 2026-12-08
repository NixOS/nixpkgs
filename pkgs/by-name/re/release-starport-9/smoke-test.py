"""Exercise the installed rs9 offline commands without network access."""

import json
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile

prefix = Path(sys.argv[1])
version = sys.argv[2]
src = Path(sys.argv[3])
cli = prefix / "bin/rs9"
templates = next(prefix.glob("lib/python3*/site-packages/rs9/_resources/consumer"))
example = src / "examples/theme-forge/theme-forge-nebular-fusion"
destinations = src / "examples/destinations.example.toml"


def run(*args, expected=0):
    p = subprocess.run(
        [str(cli), *map(str, args)],
        input="",
        text=True,
        capture_output=True,
        timeout=60,
    )
    assert p.returncode == expected, (args, p.returncode, p.stdout, p.stderr)
    # Failures write their JSON envelope to stderr.
    return p.stdout if expected == 0 else p.stderr


def run_json(*args, expected=0):
    return json.loads(run("--json", *args, expected=expected))


assert run("--version").strip() == version
assert "project" in run("--help")
doctor = run_json("doctor")
assert doctor["ok"] is True and doctor["command"] == "doctor", doctor

with tempfile.TemporaryDirectory() as td:
    work = Path(td).resolve()

    # A minimal project built from the packaged consumer templates.
    project = work / "project"
    (project / ".rs9").mkdir(parents=True)
    for name in ("project.toml", "releases.toml"):
        shutil.copyfile(templates / name, project / ".rs9" / name)
    (project / "LICENSE").write_text("MIT License\n")
    result = run_json("project", "validate", project)
    assert result["ok"] is True and result["result"]["status"] == "valid", result

    # A project without its releases file is rejected.
    (project / ".rs9/releases.toml").unlink()
    rejected = run_json("project", "validate", project, expected=1)
    assert rejected["ok"] is False, rejected

    # The upstream example with destination routing, and its offline intent.
    result = run_json("project", "validate", example, "--destinations", destinations)
    assert result["result"]["destinationsValidated"] is True, result
    intent = run_json(
        "project", "intent", example, "--destinations", destinations, "--version", "0.8.0"
    )["result"]
    assert intent["remoteState"] == "unknown", intent
    assert intent["publicationAuthority"] is False, intent
    normalized = work / "normalized.json"
    normalized.write_text(json.dumps(intent["intent"]))

    # Homebrew rendering rejects payload facts with unknown fields and
    # leaves no output behind.
    facts = work / "facts.json"
    facts.write_text(json.dumps({"name": "x.tar.gz", "unexpected": True}))
    output = work / "formula"
    rendered = run_json(
        "adapter",
        "homebrew",
        "render",
        "--normalized",
        normalized,
        "--payload-facts",
        facts,
        "--variant",
        "cli-archive",
        "--output",
        output,
        expected=1,
    )
    assert rendered["ok"] is False, rendered
    assert not output.exists(), "rejected render left output behind"
print("rs9: version, doctor, validate, rejection, intent and render rejection passed")
