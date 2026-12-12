"""Exercise the installed apgr offline, including its wrapped git."""

import hashlib
import json
import os
from pathlib import Path
import subprocess
import sys
import tempfile

prefix = Path(sys.argv[1])
version = sys.argv[2]
cli = prefix / "bin/apgr"


def run(*args, env=None, expected=0):
    p = subprocess.run(
        [str(cli), *map(str, args)],
        input="",
        text=True,
        capture_output=True,
        timeout=120,
        env=env,
    )
    assert p.returncode == expected, (args, p.returncode, p.stdout, p.stderr)
    return p.stdout


def git(repo, *args):
    subprocess.run(
        ["git", "-C", str(repo), "-c", "user.name=nixpkgs", "-c", "user.email=nixpkgs@example.org", *args],
        check=True,
        capture_output=True,
    )


assert run("--version").strip() == f"apgr {version}"

info = json.loads(run("build-info"))
assert info["version"] == version, info
assert info["corpus_fingerprint_verified"] is True, info

skills = run("skills", "list").split()
assert "python-language-profile" in skills, skills
listed = json.loads(run("skills", "list", "--json"))
assert len(listed) == len(skills), (len(listed), len(skills))

with tempfile.TemporaryDirectory() as td:
    work = Path(td).resolve()
    repo = work / "repo"
    repo.mkdir()
    git(repo, "init", "-q")
    (repo / "a.py").write_text("def f(x):\n    return x\n")
    git(repo, "add", "a.py")
    git(repo, "commit", "-qm", "one")
    (repo / "a.py").write_text("def f(x):\n    if x:\n        return 1\n    return 2\n")
    git(repo, "commit", "-qam", "two")

    hotspots = json.loads(run("--repository", repo, "analyze", "hotspots", "--format", "json"))
    paths = [entry["path"] for entry in hotspots["files"]]
    assert paths == ["a.py"], paths

    # With an empty PATH, apgr must still find git through its wrapper.
    commit = subprocess.run(
        ["git", "-C", str(repo), "rev-parse", "HEAD"], check=True, capture_output=True, text=True
    ).stdout.strip()
    status = work / "status.md"
    status.write_text("# Smoke test\n")
    outbox = work / "outbox"
    outbox.mkdir()
    isolated = {"HOME": str(work), "PATH": ""}
    common = ["--apgr-home", work / "home", "--repository", repo, "--outbox-root", outbox, "--project", "repo"]
    run(*common, "report", "show", "smoke", commit, status, "passed", "passed", env=isolated)
    report = outbox / "repo/smoke/smoke.git.show.report.txt"
    text = report.read_text()
    assert f"GIT-SHOW-REPORT-{commit}" in text and "a.py" in text, text[:500]
    assert "verified 1 record" in run(*common, "report", "verify", report, env=isolated)
print("apgr: version, build-info, skills, hotspots and git report with verification passed")
