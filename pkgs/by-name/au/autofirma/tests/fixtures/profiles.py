#!/usr/bin/env python3
"""Focused Java profile selection tests (T24) against packaged autofirma.jar.

Each case launches a fresh JVM with -Duser.home pointing at a synthetic home.
Java profile selection is tested separately from wrapper environment discovery;
wrapper auto/override/empty propagation is covered by wrapper-contracts tests.
"""

import argparse
import re
import shutil
import subprocess
import sys
import time
from pathlib import Path

RESULTS = []


def check(name, condition, detail=""):
    ok = bool(condition)
    print(f"[{'PASS' if ok else 'FAIL'}] {name}", flush=True)
    if not ok and detail:
        print("       " + str(detail).replace("\n", "\n       ")[:6000], flush=True)
    RESULTS.append((name, ok, detail))


XDG_ONLY_ERROR_CLASS = "java.io.FileNotFoundException"
XDG_ONLY_ERROR_MESSAGE = "No se ha encontrado un directorio de perfil de NSS compartido"


def analyze_xdg_only_probe(r):
    """Validate the provider result for an XDG-only synthetic home.

    Requires rc=3, one ordered marker pair, exactly one result line inside the
    markers and none outside. Admits a null selection or the concrete no-profile
    exception observed from the pinned provider, and rejects crashes, empty or
    malformed output, and contradictory or unexpected results.
    """
    if r["rc"] != 3:
        return False, f"unexpected rc={r['rc']}"
    out = r["out"]
    if not out:
        return False, "empty stdout"
    lines = out.splitlines()
    begins = [i for i, line in enumerate(lines) if line == "SELECTED_PROFILE_BEGIN"]
    ends = [i for i, line in enumerate(lines) if line == "SELECTED_PROFILE_END"]
    if len(begins) != 1 or len(ends) != 1:
        return False, f"expected one marker pair, got begin={len(begins)} end={len(ends)}"
    begin = begins[0]
    end = ends[0]
    if begin >= end:
        return False, f"markers out of order: begin={begin} end={end}"
    result_re = re.compile(r"^SELECTED_PROFILE(?:_ERROR)?=")
    results = [(i, line) for i, line in enumerate(lines) if result_re.match(line)]
    inside = [(i, line) for i, line in results if begin < i < end]
    outside = [(i, line) for i, line in results if not (begin < i < end)]
    if outside:
        return False, f"result lines outside markers: {outside}"
    if len(inside) != 1:
        return False, f"expected one result line inside markers, got {inside}"
    line = inside[0][1]
    if line.startswith("SELECTED_PROFILE="):
        value = line[len("SELECTED_PROFILE="):]
        if value != "null":
            return False, f"unexpected selected profile: {value!r}"
        return True, "selected=null"
    error = line[len("SELECTED_PROFILE_ERROR="):]
    prefix = XDG_ONLY_ERROR_CLASS + ": "
    if not error.startswith(prefix):
        return False, f"unexpected exception class/message: {error!r}"
    message = error[len(prefix):]
    if message != XDG_ONLY_ERROR_MESSAGE:
        return False, f"unexpected no-profile message: {message!r}"
    return True, f"error={XDG_ONLY_ERROR_CLASS}"


PROFILE_PAD = [
    "prefs.js",
    "times.json",
    "places.sqlite",
    "permissions.sqlite",
    "cookies.sqlite",
    "logins.json",
    "sessionstore.jsonlz4",
    "favicons.sqlite",
    "formhistory.sqlite",
    "webappsstore.sqlite",
    "dummy-1",
    "dummy-2",
]


def make_ini(rel_path, name="TestProfile"):
    return (
        "[General]\n"
        "StartWithLastProfile=1\n"
        "Version=1\n"
        "\n"
        "[Profile0]\n"
        f"Name={name}\n"
        "IsRelative=1\n"
        f"Path={rel_path}\n"
        "Default=1\n"
    )


class Suite:
    def __init__(self, args):
        self.work = Path(args.work)
        self.work.mkdir(parents=True, exist_ok=True)
        self.fixtures = Path(args.fixtures)
        self.java = args.java
        self.javac = args.javac
        self.jars = Path(args.jars)
        self.coreutils = args.coreutils
        self.homes = self.work / "homes"
        self.homes.mkdir(parents=True, exist_ok=True)
        self.tmp_root = self.work / "tmp"
        self.tmp_root.mkdir(parents=True, exist_ok=True)
        self.classes = self.work / "classes"
        self.classes.mkdir(parents=True, exist_ok=True)
        self.jar = self.jars / "lib" / "Autofirma" / "autofirma.jar"
        self.seq = 0
        self.compile_probe()

    def compile_probe(self):
        src = self.work / "ProfileProbe.java"
        shutil.copyfile(self.fixtures / "ProfileProbe.java", src)
        r = subprocess.run(
            [self.javac, "-cp", str(self.jar), "-d", str(self.classes), str(src)],
            stdout=subprocess.PIPE,
            stderr=subprocess.PIPE,
            text=True,
            timeout=60,
        )
        if r.returncode != 0:
            raise RuntimeError(f"ProfileProbe compile failed rc={r.returncode}\n{r.stdout}\n{r.stderr}")

    def new_home(self, tag):
        self.seq += 1
        home = self.homes / f"{self.seq:03d}-{tag}"
        home.mkdir(parents=True, mode=0o700)
        home.chmod(0o700)
        return home

    def new_tmp(self, tag):
        d = self.tmp_root / f"{tag}-{time.time_ns()}"
        d.mkdir(mode=0o700)
        d.chmod(0o700)
        return d

    def make_profile(self, home, root_rel, profile_rel="profiles/a", name="TestProfile",
                     pad=True):
        root = Path(home) / root_rel
        prof = root / profile_rel
        prof.mkdir(parents=True, mode=0o700, exist_ok=True)
        if pad:
            for dummy in PROFILE_PAD:
                (prof / dummy).write_text("fixture\n")
        ini = root / "profiles.ini"
        ini.write_text(make_ini(profile_rel, name))
        return prof, ini

    def run_probe(self, tag, home, env_extra=None, gate=True):
        tmp = self.new_tmp(tag)
        env = {
            "HOME": str(home),
            "TMPDIR": str(tmp),
            "XDG_CONFIG_HOME": str(Path(home) / ".config"),
            "XDG_DATA_HOME": str(Path(home) / ".local" / "share"),
            "XDG_CACHE_HOME": str(Path(home) / ".cache"),
            "XDG_STATE_HOME": str(Path(home) / ".local" / "state"),
            "PATH": self.coreutils,
            "LANG": "C",
            "LC_ALL": "C",
        }
        if env_extra:
            for k, v in env_extra.items():
                if v is None:
                    env.pop(k, None)
                else:
                    env[k] = str(v)
        cmd = [
            self.java,
            f"-Duser.home={home}",
            f"-Djava.io.tmpdir={tmp}",
            "-Djava.awt.headless=true",
        ]
        if gate:
            cmd.append("-Des.gob.afirma.keystores.mozilla.UseEnvironmentVariables=true")
        cmd.extend([
            "-cp",
            f"{self.classes}:{self.jar}",
            "ProfileProbe",
        ])
        r = subprocess.run(
            cmd,
            env=env,
            cwd=str(home),
            stdin=subprocess.DEVNULL,
            stdout=subprocess.PIPE,
            stderr=subprocess.PIPE,
            text=True,
            timeout=40,
        )
        selected = None
        m = re.search(r"^SELECTED_PROFILE=(.*)$", r.stdout, re.M)
        if m:
            selected = m.group(1)
        error = None
        merr = re.search(r"^SELECTED_PROFILE_ERROR=(.*)$", r.stdout, re.M)
        if merr:
            error = merr.group(1)
        combined = r.stdout + r.stderr
        return {
            "rc": r.returncode,
            "selected": selected,
            "error": error,
            "out": r.stdout,
            "err": r.stderr,
            "combined": combined,
        }

    def warnings(self, combined):
        return [line for line in combined.splitlines() if re.search(r"(?i)warn", line)]

    def print_summary(self):
        failed = [r for r in RESULTS if not r[1]]
        print(f"\nTOTAL={len(RESULTS)} PASS={len(RESULTS)-len(failed)} FAIL={len(failed)}")
        for name, _, detail in failed:
            print(f"FAILED: {name}")
            if detail:
                print("  " + str(detail).replace("\n", "\n  ")[:2500])
        return 1 if failed else 0


def test_profiles(suite):
    home = suite.new_home("traditional")
    traditional_profile, _ = suite.make_profile(home, ".mozilla/firefox")
    probe_result = suite.run_probe("traditional", home, gate=False)
    check("T24 traditional ~/.mozilla/firefox/profiles.ini selectable by default",
          probe_result["rc"] == 0 and probe_result["selected"] == str(traditional_profile),
          f"rc={probe_result['rc']} selected={probe_result['selected']} error={probe_result['error']} out={probe_result['out']} err={probe_result['err']}")

    home = suite.new_home("override")
    traditional_profile, _ = suite.make_profile(home, ".mozilla/firefox")
    override_prof, override_ini = suite.make_profile(home, "external-override", profile_rel="profiles/ext")
    probe_result = suite.run_probe("override", home,
                    env_extra={"AFIRMA_NSS_PROFILES_INI": str(override_ini)}, gate=True)
    check("T24 AFIRMA_NSS_PROFILES_INI with gate selects override profile",
          probe_result["rc"] == 0 and probe_result["selected"] == str(override_prof),
          f"rc={probe_result['rc']} selected={probe_result['selected']} error={probe_result['error']} out={probe_result['out']} err={probe_result['err']}")

    home = suite.new_home("gate-off")
    traditional_profile, _ = suite.make_profile(home, ".mozilla/firefox")
    override_prof, override_ini = suite.make_profile(home, "external-override", profile_rel="profiles/ext")
    probe_result = suite.run_probe("gate-off", home,
                    env_extra={"AFIRMA_NSS_PROFILES_INI": str(override_ini)}, gate=False)
    check("T24 gate off ignores override and selects traditional profile",
          probe_result["rc"] == 0 and probe_result["selected"] == str(traditional_profile) and probe_result["selected"] != str(override_prof),
          f"rc={probe_result['rc']} selected={probe_result['selected']} trad={traditional_profile} override={override_prof} out={probe_result['out']} err={probe_result['err']}")

    # XDG-only without override is not supported by Java provider discovery.
    home = suite.new_home("xdg-only")
    xdg_prof, _ = suite.make_profile(home, ".config/mozilla/firefox")
    probe_result = suite.run_probe("xdg-only", home, gate=True)
    xdg_ok, xdg_detail = analyze_xdg_only_probe(probe_result)
    check("T24 XDG-only without override is not selected as supported profile",
          xdg_ok and probe_result["selected"] != str(xdg_prof),
          f"analysis={xdg_detail} rc={probe_result['rc']} selected={probe_result['selected']} error={probe_result['error']} out={probe_result['out']} err={probe_result['err']}")

    home = suite.new_home("xdg-fallback")
    traditional_profile, _ = suite.make_profile(home, ".mozilla/firefox")
    xdg_prof, _ = suite.make_profile(home, ".config/mozilla/firefox")
    probe_result = suite.run_probe("xdg-fallback", home, gate=True)
    check("T24 XDG plus traditional without override falls back to traditional",
          probe_result["rc"] == 0 and probe_result["selected"] == str(traditional_profile) and probe_result["selected"] != str(xdg_prof),
          f"rc={probe_result['rc']} selected={probe_result['selected']} out={probe_result['out']} err={probe_result['err']}")

    # Invalid overrides fall back to traditional with a warning.
    def check_override_fallback(tag, make_value):
        home = suite.new_home(tag)
        traditional_profile, _ = suite.make_profile(home, ".mozilla/firefox")
        value = make_value(home)
        probe_result = suite.run_probe(tag, home,
                        env_extra={"AFIRMA_NSS_PROFILES_INI": str(value)}, gate=True)
        warns = suite.warnings(probe_result["combined"])
        check(f"T24 {tag} override falls back to traditional with warning",
              probe_result["rc"] == 0 and probe_result["selected"] == str(traditional_profile)
              and len(warns) > 0
              and any("se ignorara" in line for line in warns),
              f"rc={probe_result['rc']} selected={probe_result['selected']} warns={warns} out={probe_result['out']} err={probe_result['err']}")

    check_override_fallback("override-missing", lambda home: home / "missing-profiles.ini")

    def make_unreadable(home):
        p = home / "unreadable-profiles.ini"
        p.write_text(make_ini("profiles/a"))
        p.chmod(0o000)
        return p

    check_override_fallback("override-unreadable", make_unreadable)
    check_override_fallback("override-empty", lambda _home: "")

    def make_directory(home):
        p = home / "override-directory"
        p.mkdir(parents=True)
        return p

    check_override_fallback("override-directory", make_directory)

    home = suite.new_home("xdg-custom-override")
    custom_base = home / "custom-config"
    custom_prof, _ = suite.make_profile(home, "custom-config/mozilla/firefox")
    override_prof, override_ini = suite.make_profile(home, "custom-override", profile_rel="profiles/c")
    probe_result = suite.run_probe(
        "xdg-custom-override", home,
        env_extra={
            "XDG_CONFIG_HOME": str(custom_base),
            "AFIRMA_NSS_PROFILES_INI": str(override_ini),
        },
        gate=True,
    )
    check("T24 custom XDG_CONFIG_HOME with override selects override profile",
          probe_result["rc"] == 0 and probe_result["selected"] == str(override_prof),
          f"rc={probe_result['rc']} selected={probe_result['selected']} custom={custom_prof} out={probe_result['out']} err={probe_result['err']}")


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--work", required=True)
    parser.add_argument("--fixtures", required=True)
    parser.add_argument("--java", required=True)
    parser.add_argument("--javac", required=True)
    parser.add_argument("--jars", required=True)
    parser.add_argument("--coreutils", required=True)
    args = parser.parse_args()
    S = Suite(args)
    try:
        test_profiles(S)
    except Exception as exc:
        import traceback
        traceback.print_exc()
        check("T24 completed without harness exception", False, repr(exc))
    sys.exit(S.print_summary())


if __name__ == "__main__":
    main()
