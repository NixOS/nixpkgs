#!/usr/bin/env python3
"""Focused functional tests for AutoFirma generated launcher scripts.

All wrappers are copies of the generated scripts in the Nix store; only the
store path and absolute certutil paths are substituted where a test requires
fixtures or labelled shims. All shims in this file are test observation shims,
not real Java or certutil.
"""

import argparse
import hashlib
import importlib.util
import os
import shlex
import shutil
import signal
import stat
import subprocess
import sys
import time
from pathlib import Path
from types import SimpleNamespace

RESULTS = []


def check(name, condition, detail=""):
    ok = bool(condition)
    print(f"[{'PASS' if ok else 'FAIL'}] {name}", flush=True)
    if not ok and detail:
        print("       " + str(detail).replace("\n", "\n       ")[:6000], flush=True)
    RESULTS.append((name, ok, detail))


def sha256_bytes(data):
    return hashlib.sha256(data).hexdigest()


def sha256_file(path):
    h = hashlib.sha256()
    with open(path, "rb") as fh:
        for chunk in iter(lambda: fh.read(65536), b""):
            h.update(chunk)
    return h.hexdigest()


def snapshot_tree(path):
    path = Path(path)
    if not path.exists() and not path.is_symlink():
        return None
    result = {}
    if path.is_symlink() or not path.is_dir():
        file_stat = os.lstat(path)
        if stat.S_ISLNK(file_stat.st_mode):
            return {".": ("l", os.readlink(path))}
        if stat.S_ISREG(file_stat.st_mode):
            return {".": ("f", stat.S_IMODE(file_stat.st_mode), sha256_file(path))}
        return {".": ("o", stat.S_IMODE(file_stat.st_mode))}
    for root, dirs, files in os.walk(path):
        for name in sorted(dirs + files):
            p = Path(root) / name
            rel = str(p.relative_to(path))
            file_stat = os.lstat(p)
            if stat.S_ISLNK(file_stat.st_mode):
                result[rel] = ("l", os.readlink(p))
            elif stat.S_ISDIR(file_stat.st_mode):
                result[rel] = ("d", stat.S_IMODE(file_stat.st_mode))
            elif stat.S_ISREG(file_stat.st_mode):
                result[rel] = ("f", stat.S_IMODE(file_stat.st_mode), sha256_file(p))
            else:
                result[rel] = ("o", stat.S_IMODE(file_stat.st_mode))
    return result


def parse_nul_tokens(data):
    parts = data.split(b"\0")
    if parts and parts[-1] == b"":
        parts.pop()
    return parts


def load_module(path, name):
    spec = importlib.util.spec_from_file_location(name, str(path))
    mod = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(mod)
    return mod


class Suite:
    def __init__(self, args):
        self.work = Path(args.work)
        self.work.mkdir(parents=True, exist_ok=True)
        self.fixtures = Path(args.fixtures)
        self.bash = args.bash
        self.coreutils = args.coreutils
        self.diffutils = args.diffutils
        self.findutils = args.findutils
        self.util_linux = args.util_linux
        self.wrapper_app_src = Path(args.wrapper_app)
        self.wrapper_setup_src = Path(args.wrapper_setup)
        self.jars = args.jars
        self.version = args.version
        self.openssl = args.openssl
        self.old_certutil = args.old_certutil
        self.new_certutil = args.new_certutil
        self.fixture_a = args.fixture_store_a
        self.fixture_b = args.fixture_store_b
        self.pty = load_module(Path(args.pty_helper), "pty_run")
        self.home_seq = 0
        self.wrapper_seq = 0
        self.shims = self.work / "shims"
        self.shims.mkdir(parents=True, exist_ok=True)
        self.tmp_root = self.work / "tmp"
        self.tmp_root.mkdir(parents=True, exist_ok=True)
        self.logs = self.work / "logs"
        self.logs.mkdir(parents=True, exist_ok=True)
        self.wrappers = self.work / "wrappers"
        self.wrappers.mkdir(parents=True, exist_ok=True)
        self.homes = self.work / "homes"
        self.homes.mkdir(parents=True, exist_ok=True)
        self._install_shims()
        self._make_cas()

    def _install_shims(self):
        template = (self.fixtures / "java-shim.sh").read_text()
        java = self.shims / "java"
        java.write_text(template.replace("#!@BASH@", f"#!{self.bash}"))
        java.chmod(0o755)
        ct_template = (self.fixtures / "certutil-shim.sh").read_text()
        self.old_shim = self.shims / "old-certutil"
        self.new_shim = self.shims / "new-certutil"
        self.old_shim.write_text(ct_template.replace("#!@BASH@", f"#!{self.bash}"))
        self.new_shim.write_text(ct_template.replace("#!@BASH@", f"#!{self.bash}"))
        self.old_shim.chmod(0o755)
        self.new_shim.chmod(0o755)

    def _make_cas(self):
        self.cas = {}
        ca_dir = self.work / "cas"
        ca_dir.mkdir(parents=True, exist_ok=True)
        for name in ("canonical", "lower", "mixed", "unrelated"):
            pem = ca_dir / f"{name}.pem"
            key = ca_dir / f"{name}.key"
            der = ca_dir / f"{name}.der"
            subprocess.run(
                [
                    self.openssl,
                    "req",
                    "-x509",
                    "-newkey",
                    "rsa:2048",
                    "-nodes",
                    "-sha256",
                    "-keyout",
                    str(key),
                    "-out",
                    str(pem),
                    "-days",
                    "2",
                    "-subj",
                    f"/CN=AutoFirma Test {name}",
                ],
                check=True,
                stdout=subprocess.DEVNULL,
                stderr=subprocess.DEVNULL,
            )
            subprocess.run(
                [
                    self.openssl,
                    "x509",
                    "-in",
                    str(pem),
                    "-outform",
                    "DER",
                    "-out",
                    str(der),
                ],
                check=True,
                stdout=subprocess.DEVNULL,
                stderr=subprocess.DEVNULL,
            )
            self.cas[name] = (der, sha256_file(der))

    def new_home(self, tag, name=None):
        if name is None:
            self.home_seq += 1
            name = f"{self.home_seq:03d}-{tag}"
        home = self.homes / name
        if home.exists() or home.is_symlink():
            if home.is_symlink() or not home.is_dir():
                home.unlink()
            else:
                shutil.rmtree(home)
        home.mkdir(parents=True, mode=0o700)
        home.chmod(0o700)
        return home

    def new_tmp(self, tag):
        d = self.tmp_root / f"{tag}-{time.time_ns()}"
        d.mkdir(mode=0o700)
        d.chmod(0o700)
        return d

    def new_logdir(self, tag):
        d = self.logs / f"{tag}-{time.time_ns()}"
        d.mkdir(parents=True)
        return d

    def base_path(self, fault_dir=None):
        parts = []
        if fault_dir is not None:
            parts.append(str(fault_dir))
        parts.extend([
            str(self.shims),
            self.coreutils,
            self.diffutils,
            self.findutils,
            self.util_linux,
        ])
        return os.pathsep.join(parts)

    def env(self, home, tmpdir=None, extra=None, fault_dir=None,
            java_log=None, cert_state=None, cert_log=None):
        home = Path(home)
        tmp = Path(tmpdir) if tmpdir is not None else self.new_tmp("tmp")
        env = {
            "HOME": str(home),
            "TMPDIR": str(tmp),
            "XDG_CONFIG_HOME": str(home / ".config"),
            "XDG_DATA_HOME": str(home / ".local" / "share"),
            "XDG_CACHE_HOME": str(home / ".cache"),
            "XDG_STATE_HOME": str(home / ".local" / "state"),
            "PATH": self.base_path(fault_dir),
            "LANG": "C",
            "LC_ALL": "C",
        }
        if java_log is not None:
            env["JAVA_SHIM_LOG_DIR"] = str(java_log)
        if cert_state is not None:
            env["CERTUTIL_SHIM_STATE"] = str(cert_state)
        if cert_log is not None:
            env["CERTUTIL_SHIM_LOG"] = str(cert_log)
        if extra:
            for key, value in extra.items():
                if value is None:
                    env.pop(key, None)
                else:
                    env[key] = str(value)
        return env

    def wrapper_copy(self, wrapper_role, tag=None, fixture_store=None, certutil=False):
        self.wrapper_seq += 1
        if tag is None:
            tag = f"{wrapper_role}-{self.wrapper_seq}"
        src = self.wrapper_app_src if wrapper_role == "app" else self.wrapper_setup_src
        text = src.read_text()
        if fixture_store is not None:
            old = f"{self.jars}/lib/Autofirma"
            count = text.count(old)
            if count != 1:
                raise AssertionError(f"fixture substitution count {count} != 1 for {old}")
            new = f"{fixture_store}/lib/Autofirma"
            text = text.replace(old, new)
            if text.count(new) != 1:
                raise AssertionError("fixture path substitution verification failed")
        if certutil:
            old_path = self.old_certutil
            new_path = self.new_certutil
            old_count = text.count(old_path)
            new_count = text.count(new_path)
            if old_count != 1 or new_count != 1:
                raise AssertionError(
                    f"certutil path counts old={old_count} new={new_count} != 1"
                )
            text = text.replace(old_path, str(self.old_shim))
            text = text.replace(new_path, str(self.new_shim))
            if self.old_certutil in text or self.new_certutil in text:
                raise AssertionError("old real certutil path still present")
            if text.count(str(self.old_shim)) != 1 or text.count(str(self.new_shim)) != 1:
                raise AssertionError("certutil shim substitution verification failed")
        dest_dir = self.wrappers / tag
        dest_dir.mkdir(parents=True, exist_ok=True)
        dest = dest_dir / ("autofirma-run" if wrapper_role == "app" else "autofirma-setup-run")
        dest.write_text(text)
        dest.chmod(0o755)
        return dest

    def run_wrapper(self, wrapper, argv=(), env=None, cwd=None, timeout=30,
                    close_stdin=False):
        def preexec():
            os.setsid()
            if close_stdin:
                try:
                    os.close(0)
                except OSError:
                    pass

        stdin_arg = None if close_stdin else subprocess.DEVNULL
        proc = subprocess.Popen(
            [self.bash, str(wrapper), *list(argv)],
            env=env,
            cwd=str(cwd or env["HOME"]),
            stdin=stdin_arg,
            stdout=subprocess.PIPE,
            stderr=subprocess.PIPE,
            preexec_fn=preexec,
        )
        timed_out = False
        try:
            out, err = proc.communicate(timeout=timeout)
        except subprocess.TimeoutExpired:
            timed_out = True
            try:
                os.killpg(proc.pid, signal.SIGKILL)
            except ProcessLookupError:
                pass
            out, err = proc.communicate(timeout=5)
        rc = proc.wait(timeout=5)
        return SimpleNamespace(
            rc=rc,
            stdout=out,
            stderr=err,
            out=out.decode("utf-8", "replace"),
            err=err.decode("utf-8", "replace"),
            timed_out=timed_out,
            pid=proc.pid,
        )

    def spawn_wrapper(self, wrapper, argv=(), env=None, cwd=None):
        def preexec():
            os.setsid()

        return subprocess.Popen(
            [self.bash, str(wrapper), *list(argv)],
            env=env,
            cwd=str(cwd or env["HOME"]),
            stdin=subprocess.DEVNULL,
            stdout=subprocess.PIPE,
            stderr=subprocess.PIPE,
            preexec_fn=preexec,
        )

    def finish_proc(self, proc, timeout=30, name="process"):
        timed_out = False
        try:
            out, err = proc.communicate(timeout=timeout)
        except subprocess.TimeoutExpired:
            timed_out = True
            try:
                os.killpg(proc.pid, signal.SIGKILL)
            except ProcessLookupError:
                pass
            out, err = proc.communicate(timeout=5)
        rc = proc.wait(timeout=5)
        if timed_out:
            check(f"{name} terminated within bounded timeout", False, "timeout expired")
        return SimpleNamespace(
            rc=rc,
            stdout=out,
            stderr=err,
            out=out.decode("utf-8", "replace"),
            err=err.decode("utf-8", "replace"),
            timed_out=timed_out,
            pid=proc.pid,
        )

    def wait_file(self, path, timeout=15):
        path = Path(path)
        deadline = time.monotonic() + timeout
        while time.monotonic() < deadline:
            if path.exists():
                return True
            time.sleep(0.05)
        return False

    def store_dir(self, store_root):
        return Path(store_root) / "lib" / "Autofirma"

    def marker_bytes(self, store_root):
        manifest = self.store_dir(store_root) / "payload.sha256"
        manifest_hash = sha256_file(manifest)
        return f"{self.version}\n{manifest_hash}\n".encode()

    def prep_state(self, home, store_root):
        home = Path(home)
        home.mkdir(parents=True, exist_ok=True, mode=0o700)
        home.chmod(0o700)
        app = home / ".local" / "share" / "autofirma"
        app.mkdir(parents=True, mode=0o700, exist_ok=True)
        app.chmod(0o700)
        store_dir = self.store_dir(store_root)
        for name in ("autofirma.jar", "autofirmaConfigurador.jar", "Autofirma.png"):
            shutil.copyfile(store_dir / name, app / name)
            (app / name).chmod(0o600)
        marker_data = self.marker_bytes(store_root)
        marker = app / ".nix-version"
        marker.write_bytes(marker_data)
        marker.chmod(0o600)
        return app

    def app_dir(self, home):
        return Path(home) / ".local" / "share" / "autofirma"

    def place_ca(self, home, ca_name, filename="Autofirma_ROOT.cer"):
        app = self.app_dir(home)
        app.mkdir(parents=True, mode=0o700, exist_ok=True)
        app.chmod(0o700)
        der, _ = self.cas[ca_name]
        dest = app / filename
        if dest.exists() or dest.is_symlink():
            dest.unlink()
        shutil.copyfile(der, dest)
        dest.chmod(0o600)
        return dest

    def make_fake_store(self, db_dir, cert9=True, key4=True, cert8=False):
        db_dir = Path(db_dir)
        db_dir.mkdir(parents=True, mode=0o700, exist_ok=True)
        db_dir.chmod(0o700)
        for name, present in (("cert9.db", cert9), ("key4.db", key4), ("cert8.db", cert8)):
            path = db_dir / name
            if present and not path.exists() and not path.is_symlink():
                path.write_bytes(b"fake-" + name.encode())
                path.chmod(0o600)
        return db_dir

    def java_record(self, log_dir, role="app"):
        log_dir = Path(log_dir)
        rec = {"log_dir": log_dir, "role": role}
        role_file = log_dir / f"{role}.role"
        if not role_file.exists():
            return None
        rec["role_value"] = role_file.read_text().strip()
        argc_path = log_dir / f"{role}.argc"
        argc = int(argc_path.read_text().strip()) if argc_path.exists() else 0
        argv_bytes = (log_dir / f"{role}.argv").read_bytes() if (log_dir / f"{role}.argv").exists() else b""
        parts = parse_nul_tokens(argv_bytes)[:argc]
        rec["argv"] = [p.decode("utf-8", "surrogateescape") for p in parts]
        jarpath = (log_dir / f"{role}.jarpath").read_bytes() if (log_dir / f"{role}.jarpath").exists() else b""
        jparts = parse_nul_tokens(jarpath)
        rec["jarpath"] = jparts[0].decode("utf-8", "surrogateescape") if jparts else ""
        rec["property"] = (log_dir / f"{role}.property").read_text().strip() if (log_dir / f"{role}.property").exists() else ""
        rec["fds"] = (log_dir / f"{role}.fds").read_text().strip() if (log_dir / f"{role}.fds").exists() else ""
        prof = (log_dir / f"{role}.profile_env").read_bytes() if (log_dir / f"{role}.profile_env").exists() else b""
        tokens = parse_nul_tokens(prof)
        if tokens and tokens[0] == b"SET":
            rec["profile_env_set"] = True
            rec["profile_env"] = tokens[1].decode("utf-8", "surrogateescape") if len(tokens) > 1 else ""
        else:
            rec["profile_env_set"] = False
            rec["profile_env"] = None
        gtk = (log_dir / f"{role}.gtk_theme").read_bytes() if (log_dir / f"{role}.gtk_theme").exists() else b""
        tokens = parse_nul_tokens(gtk)
        if tokens and tokens[0] == b"SET":
            rec["gtk_theme_set"] = True
            rec["gtk_theme"] = tokens[1].decode("utf-8", "surrogateescape") if len(tokens) > 1 else ""
        else:
            rec["gtk_theme_set"] = False
            rec["gtk_theme"] = None
        for key, suffix in (("hash_before", "jar_hash_before"), ("hash_after", "jar_hash_after")):
            p = log_dir / f"{role}.{suffix}"
            rec[key] = p.read_text().strip() if p.exists() else ""
        return rec

    def cert_records(self, log_dir):
        path = Path(log_dir) / "certutil.records"
        if not path.exists():
            return []
        tokens = parse_nul_tokens(path.read_bytes())
        records = []
        if len(tokens) % 9 != 0:
            raise AssertionError(f"malformed certutil records token count {len(tokens)}")
        for i in range(0, len(tokens), 9):
            fields = [t.decode("utf-8", "surrogateescape") for t in tokens[i:i + 9]]
            records.append({
                "id": fields[0],
                "op": fields[1],
                "db": fields[2],
                "passfile": fields[3],
                "nick": fields[4],
                "trust": fields[5],
                "import_hash": fields[6],
                "import_path": fields[7],
                "pass_mode": fields[8],
            })
        return records

    def cert_gtk_theme(self, log_dir):
        path = Path(log_dir) / "certutil.gtk_theme"
        if not path.exists():
            return []
        tokens = parse_nul_tokens(path.read_bytes())
        themes = []
        i = 0
        while i < len(tokens):
            if tokens[i] == b"SET" and i + 1 < len(tokens):
                themes.append(tokens[i + 1].decode("utf-8", "surrogateescape"))
                i += 2
            elif tokens[i] == b"UNSET":
                themes.append(None)
                i += 1
            else:
                raise AssertionError(
                    f"malformed certutil GTK theme log at token {i}"
                )
        return themes

    def make_fault_dir(self, tag, command, real_command=None):
        d = self.work / "faults" / f"{tag}-{time.time_ns()}"
        d.mkdir(parents=True)
        real = real_command or str(Path(self.coreutils) / command)
        script = d / command
        script.write_text(
            f"#!{self.bash}\n"
            f"# Test fault shim for {command}; fails only when an argument contains\n"
            f"# the path stored in FAULT_TARGET_SUBSTR, otherwise execs the real tool.\n"
            "target=\"${FAULT_TARGET_SUBSTR:-}\"\n"
            "if [ -n \"$target\" ]; then\n"
            "  for arg in \"$@\"; do\n"
            "    case \"$arg\" in\n"
            "      *\"$target\"*) echo \"[-] test fault shim injected failure for %s\" \"$target\" >&2; exit 99 ;;\n"
            "    esac\n"
            "  done\n"
            "fi\n"
            f"exec {shlex.quote(real)} \"$@\"\n"
        )
        script.chmod(0o755)
        return d

    def print_summary(self):
        failed = [r for r in RESULTS if not r[1]]
        print(f"\nTOTAL={len(RESULTS)} PASS={len(RESULTS)-len(failed)} FAIL={len(failed)}")
        for name, _, detail in failed:
            print(f"FAILED: {name}")
            if detail:
                print("  " + str(detail).replace("\n", "\n  ")[:2000])
        return 1 if failed else 0


USE_ENV_VARS_PROPERTY = "-Des.gob.afirma.keystores.mozilla.UseEnvironmentVariables=true"

APP_OPTS = [
    "-Djdk.tls.maxHandshakeMessageSize=65536",
    "-Dswing.defaultlaf=javax.swing.plaf.metal.MetalLookAndFeel",
]


def common_app_run(S, tag, home, wrapper, extra_env=None, argv=(), timeout=20,
                   log_tag=None):
    log_dir = S.new_logdir(log_tag or tag)
    tmp = S.new_tmp(tag)
    env = S.env(
        home,
        tmpdir=tmp,
        java_log=log_dir,
        extra=extra_env,
    )
    result = S.run_wrapper(wrapper, argv, env, cwd=home, timeout=timeout)
    return result, log_dir, tmp, env


def test_t08(S):
    home = S.new_home("t08")
    wrapper = S.wrapper_copy("app", tag="t08-app")
    result, log_dir, _, _ = common_app_run(S, "t08-zero", home, wrapper)
    check("T08 app zero-arg launch exit 0", result.rc == 0 and not result.timed_out,
          f"rc={result.rc} err={result.err}")
    store_dir = S.store_dir(S.jars)
    marker_data = S.marker_bytes(S.jars)
    app = S.app_dir(home)
    check("T08 fresh payload copied and marker has two lines",
          (app / "autofirma.jar").exists()
          and sha256_file(app / "autofirma.jar") == sha256_file(store_dir / "autofirma.jar")
          and sha256_file(app / "autofirmaConfigurador.jar") == sha256_file(store_dir / "autofirmaConfigurador.jar")
          and sha256_file(app / "Autofirma.png") == sha256_file(store_dir / "Autofirma.png")
          and (app / ".nix-version").read_bytes() == marker_data
          and len((app / ".nix-version").read_bytes().splitlines()) == 2,
          f"marker={((app / '.nix-version').read_bytes() if (app / '.nix-version').exists() else b'')!r}")
    rec = S.java_record(log_dir, "app")
    check("T08 java sees app role and exact JVM options with zero args",
          rec is not None and rec["role_value"] == "app"
          and rec["argv"] == APP_OPTS + ["-jar", str(app / "autofirma.jar")]
          and rec["jarpath"] == str(app / "autofirma.jar")
          and rec["profile_env_set"] is False
          and rec["hash_after"] == sha256_file(store_dir / "autofirma.jar"),
          f"rec={rec}")
    check("T08 app receives forced GTK_THEME=Adwaita",
          rec is not None and rec["gtk_theme_set"] is True
          and rec["gtk_theme"] == "Adwaita",
          f"rec={rec}")
    check("T08 fresh launch has clean stderr", result.err == "", result.err)

    log_dir2 = S.new_logdir("t08-status")
    env2 = S.env(home, tmpdir=S.new_tmp("t08-status"), java_log=log_dir2,
                 extra={"JAVA_SHIM_STATUS": "42"})
    result2 = S.run_wrapper(wrapper, ["--flag", "value"], env2, cwd=home, timeout=20)
    rec2 = S.java_record(log_dir2, "app")
    check("T08 app propagates Java exit status 42",
          result2.rc == 42 and not result2.timed_out,
          f"rc={result2.rc} err={result2.err}")
    check("T08 user argv appended after -jar path",
          rec2 is not None
          and rec2["argv"] == APP_OPTS + ["-jar", str(app / "autofirma.jar"), "--flag", "value"],
          f"rec={rec2}")


def test_t13(S):
    cases = [
        ("space", "t13 home with space"),
        ("newline", "t13 newline\nhome"),
        ("glob", "t13 glob*?[abc] home"),
        ("dash", "t13/dash-parent/-leading-dash-home"),
    ]
    for label, name in cases:
        home = S.new_home(f"t13-{label}", name=name)
        wrapper = S.wrapper_copy("app", tag=f"t13-{label}")
        result, log_dir, _, _ = common_app_run(
            S, f"t13-{label}", home, wrapper, timeout=20
        )
        app = S.app_dir(home)
        store_dir = S.store_dir(S.jars)
        marker_data = S.marker_bytes(S.jars)
        rec = S.java_record(log_dir, "app")
        check(f"T13 weird HOME ({label}) byte-exact launch",
              result.rc == 0 and not result.timed_out
              and result.err == ""
              and (app / "autofirma.jar").read_bytes() == (store_dir / "autofirma.jar").read_bytes()
              and (app / "autofirmaConfigurador.jar").read_bytes() == (store_dir / "autofirmaConfigurador.jar").read_bytes()
              and (app / "Autofirma.png").read_bytes() == (store_dir / "Autofirma.png").read_bytes()
              and (app / ".nix-version").read_bytes() == marker_data
              and rec is not None
              and rec["jarpath"] == str(app / "autofirma.jar")
              and rec["argv"][-1] == str(app / "autofirma.jar"),
              f"rc={result.rc} err={result.err!r} rec={rec}")


def test_t14(S):
    home = S.new_home("t14")
    wrapper = S.wrapper_copy("app", tag="t14-app")
    canary = S.work / "t14-command-canary"
    if canary.exists():
        canary.unlink()
    args = [
        "",
        "arg with space",
        '"double" and \'single\'',
        "amp&ersand",
        "line1\nline2",
        "-leading-dash",
        "--double-dash",
        "glob*?[abc]",
        f"$(touch {canary})",
        f"`touch {canary}`",
        "afirma://sign?uri=https%3A%2F%2Fexample.invalid%2Fa%20b&x=1%262",
        "$HOME/$PATH/${USER}",
    ]
    result, log_dir, _, _ = common_app_run(
        S, "t14-args", home, wrapper, argv=args, timeout=20
    )
    app = S.app_dir(home)
    rec = S.java_record(log_dir, "app")
    expected = APP_OPTS + ["-jar", str(app / "autofirma.jar")] + args
    check("T14 argv and URI preserved byte/NUL-exact",
          result.rc == 0 and not result.timed_out and result.err == ""
          and rec is not None and rec["argv"] == expected,
          f"rc={result.rc} err={result.err} got={rec['argv'] if rec else None} expected={expected}")
    check("T14 no command substitution canary created", not canary.exists(),
          f"canary exists: {canary}")


def test_t24_wrapper_env(S):
    # Auto XDG default path.
    home = S.new_home("t24-xdg-auto")
    ini = home / ".config" / "mozilla" / "firefox" / "profiles.ini"
    ini.parent.mkdir(parents=True, exist_ok=True)
    ini.write_text("[Profile0]\nName=auto\nIsRelative=1\nPath=profiles/a\nDefault=1\n")
    wrapper = S.wrapper_copy("app", tag="t24-xdg-auto")
    result, log_dir, _, _ = common_app_run(S, "t24-xdg-auto", home, wrapper)
    rec = S.java_record(log_dir, "app")
    check("T24 wrapper auto XDG profiles.ini sets env and gate property",
          result.rc == 0 and rec is not None
          and rec["profile_env_set"] and rec["profile_env"] == str(ini)
          and rec["property"] == USE_ENV_VARS_PROPERTY
          and USE_ENV_VARS_PROPERTY in rec["argv"],
          f"rc={result.rc} rec={rec} err={result.err}")

    # Custom XDG_CONFIG_HOME.
    home = S.new_home("t24-xdg-custom")
    custom_base = home / "custom-xdg"
    ini = custom_base / "mozilla" / "firefox" / "profiles.ini"
    ini.parent.mkdir(parents=True, exist_ok=True)
    ini.write_text("[Profile0]\nName=custom\nIsRelative=1\nPath=profiles/c\nDefault=1\n")
    wrapper = S.wrapper_copy("app", tag="t24-xdg-custom")
    result, log_dir, _, _ = common_app_run(
        S, "t24-xdg-custom", home, wrapper,
        extra_env={"XDG_CONFIG_HOME": str(custom_base)},
    )
    rec = S.java_record(log_dir, "app")
    check("T24 wrapper custom XDG_CONFIG_HOME selects custom profiles.ini",
          result.rc == 0 and rec is not None
          and rec["profile_env_set"] and rec["profile_env"] == str(ini)
          and USE_ENV_VARS_PROPERTY in rec["argv"],
          f"rc={result.rc} rec={rec} err={result.err}")

    # Non-empty override preserved and enables gate.
    home = S.new_home("t24-override")
    override = home / "external" / "override-profiles.ini"
    wrapper = S.wrapper_copy("app", tag="t24-override")
    result, log_dir, _, _ = common_app_run(
        S, "t24-override", home, wrapper,
        extra_env={"AFIRMA_NSS_PROFILES_INI": str(override)},
    )
    rec = S.java_record(log_dir, "app")
    check("T24 wrapper non-empty override preserved and gate added",
          result.rc == 0 and rec is not None
          and rec["profile_env_set"] and rec["profile_env"] == str(override)
          and USE_ENV_VARS_PROPERTY in rec["argv"],
          f"rc={result.rc} rec={rec} err={result.err}")

    # Defined empty override opts out of auto XDG and gate.
    home = S.new_home("t24-empty")
    ini = home / ".config" / "mozilla" / "firefox" / "profiles.ini"
    ini.parent.mkdir(parents=True, exist_ok=True)
    ini.write_text("[Profile0]\nName=auto\nIsRelative=1\nPath=profiles/a\nDefault=1\n")
    wrapper = S.wrapper_copy("app", tag="t24-empty")
    result, log_dir, _, _ = common_app_run(
        S, "t24-empty", home, wrapper,
        extra_env={"AFIRMA_NSS_PROFILES_INI": ""},
    )
    rec = S.java_record(log_dir, "app")
    gate = USE_ENV_VARS_PROPERTY
    check("T24 wrapper defined empty override disables auto XDG and gate",
          result.rc == 0 and rec is not None
          and rec["profile_env_set"] and rec["profile_env"] == ""
          and gate not in rec["argv"]
          and rec["property"] == "",
          f"rc={result.rc} rec={rec} err={result.err}")


def test_t09(S):
    for rc_expected in (23, 42, 255):
        tag = f"t09-{rc_expected}"
        home = S.new_home(tag)
        app = S.prep_state(home, S.fixture_a)
        S.place_ca(home, "canonical")
        store = S.make_fake_store(home / ".mozilla" / "firefox" / "profiles" / "p")
        before_store = snapshot_tree(store)
        before_files = named_file_state(app)
        before_ca = ca_state(app)
        wrapper = S.wrapper_copy("setup", tag=tag, fixture_store=S.fixture_a, certutil=True)
        log_dir = S.new_logdir(tag)
        cert_log = S.new_logdir(tag + "-cert")
        cert_state = S.work / f"cert-state-{tag}"
        cert_state.mkdir(parents=True, exist_ok=True)
        tmp = S.new_tmp(tag)
        env = S.env(
            home, tmpdir=tmp, java_log=log_dir, cert_state=cert_state,
            cert_log=cert_log,
            extra={"JAVA_SHIM_CONFIGURATOR_STATUS": str(rc_expected)},
        )
        result = S.run_wrapper(wrapper, env=env, cwd=home, timeout=20)
        rec = S.java_record(log_dir, "configurator")
        expected_line = f"[-] AutoFirma configurator failed with exit code {rc_expected}"
        check(f"T09 setup propagates configurator exit code {rc_expected}",
              result.rc == rc_expected and not result.timed_out
              and expected_line in result.err
              and rec is not None and rec["role_value"] == "configurator"
              and rec["gtk_theme_set"] is True and rec["gtk_theme"] == "Adwaita",
              f"rc={result.rc} err={result.err} rec={rec}")
        check(f"T09 failed configurator ({rc_expected}) does not call certutil or mutate CA/store",
              S.cert_records(cert_log) == []
              and snapshot_tree(store) == before_store
              and named_file_state(app) == before_files
              and ca_state(app) == before_ca
              and S.java_record(log_dir, "app") is None,
              f"cert={S.cert_records(cert_log)} err={result.err}")


def named_file_state(app, names=("autofirma.jar", "autofirmaConfigurador.jar", "Autofirma.png", ".nix-version")):
    state = {}
    app = Path(app)
    for name in names:
        path = app / name
        if path.exists() and not path.is_symlink() and path.is_file():
            state[name] = (stat.S_IMODE(path.stat().st_mode), sha256_file(path))
        elif path.is_symlink():
            state[name] = ("symlink", os.readlink(path))
        else:
            state[name] = None
    return state


def ca_state(app):
    state = {}
    for name in ("Autofirma_ROOT.cer", "autofirma_ROOT.cer", "AutoFirma_ROOT.cer"):
        p = Path(app) / name
        if p.exists() and not p.is_symlink() and p.is_file():
            state[name] = (stat.S_IMODE(p.stat().st_mode), sha256_file(p))
        elif p.is_symlink():
            state[name] = ("symlink", os.readlink(p))
    return state


def run_prep_fault(
    S, tag, wrapper_role, command=None, target=None, prestate=False,
    bash_env_hook=None, fixture=None, setup_ca=False,
):
    home = S.new_home(tag)
    store_root = fixture or S.jars
    app = S.app_dir(home)
    if prestate:
        S.prep_state(home, store_root)
    if setup_ca:
        S.place_ca(home, "canonical")
        S.make_fake_store(home / ".mozilla" / "firefox" / "profiles" / "p")
    before_files = named_file_state(app)
    before_ca = ca_state(app)
    wrapper = S.wrapper_copy(
        wrapper_role,
        tag=tag,
        fixture_store=fixture,
        certutil=(wrapper_role == "setup"),
    )
    log_dir = S.new_logdir(tag)
    cert_log = S.new_logdir(tag + "-cert")
    cert_state = S.work / f"cert-state-{tag}"
    cert_state.mkdir(parents=True, exist_ok=True)
    tmp = S.new_tmp(tag)
    fault_dir = None
    extra = {}
    if command is not None:
        fault_dir = S.make_fault_dir(tag, command)
        extra["FAULT_TARGET_SUBSTR"] = target.replace("{HOME}", str(home)) if target else target
    if bash_env_hook is not None:
        hook = S.work / f"hook-{tag}.sh"
        hook.write_text(bash_env_hook)
        hook.chmod(0o600)
        extra["BASH_ENV"] = str(hook)
    env = S.env(
        home, tmpdir=tmp, java_log=log_dir, cert_state=cert_state,
        cert_log=cert_log, extra=extra, fault_dir=fault_dir,
    )
    result = S.run_wrapper(wrapper, env=env, cwd=home, timeout=20)
    return SimpleNamespace(
        app=app, log_dir=log_dir, cert_log=cert_log, result=result,
        before_files=before_files, before_ca=before_ca,
    )


def assert_prep_failure_clean(S, name, case, expect_msg="", expect_rc=1, prestate=False):
    result = case.result
    recs = S.cert_records(case.cert_log)
    marker = case.app / ".nix-version"
    if prestate:
        marker_ok = named_file_state(case.app) == case.before_files
    else:
        marker_ok = not marker.exists() and not marker.is_symlink()
    ok = (
        not result.timed_out
        and result.rc == expect_rc
        and (expect_msg == "" or expect_msg in result.err)
        and S.java_record(case.log_dir, "app") is None
        and S.java_record(case.log_dir, "configurator") is None
        and not case.log_dir.joinpath("app.role").exists()
        and not case.log_dir.joinpath("configurator.role").exists()
        and recs == []
        and marker_ok
        and ca_state(case.app) == case.before_ca
    )
    check(name, ok,
          f"rc={result.rc} err={result.err!r} recs={recs} marker_ok={marker_ok}")
    return ok


def test_t10(S):
    cases = [
        ("app-mkdir", "app", "mkdir", "{HOME}/.local/share/autofirma", False,
         "Failed to create AutoFirma directory", False),
        ("app-copy", "app", "cp", "/stage/autofirma.jar", False,
         "Failed to stage payload file: autofirma.jar", False),
        ("app-marker", "app", "sha256sum", "/.nix-version.tmp", False,
         "Temporary version marker verification failed", False),
        ("app-chmod", "app", "chmod", "/stage/autofirma.jar", False,
         "Failed to set permissions on staged payload file", False),
        ("setup-mkdir", "setup", "mkdir", "{HOME}/.local/share/autofirma", False,
         "Failed to create AutoFirma directory", False),
        ("setup-copy", "setup", "cp", "/stage/autofirma.jar", False,
         "Failed to stage payload file: autofirma.jar", False),
        ("setup-marker", "setup", "sha256sum", "/.nix-version.tmp", False,
         "Temporary version marker verification failed", False),
        ("setup-chmod", "setup", "chmod", "/stage/autofirma.jar", False,
         "Failed to set permissions on staged payload file", False),
    ]
    for tag, wrapper_role, command, target, prestate, msg, setup_ca in cases:
        tmp_case_tag = f"t10-{tag}"
        case = run_prep_fault(
            S, tmp_case_tag, wrapper_role, command, target,
            prestate=prestate, setup_ca=setup_ca,
        )
        assert_prep_failure_clean(
            S, f"T10 {tag} preparation failure is nonzero, no Java/certutil, no trusted marker",
            case, expect_msg=msg, prestate=prestate,
        )

    # Lock path failures with previous state: symlinked payload lock and setup lock.
    home = S.new_home("t10-app-lock")
    app = S.prep_state(home, S.jars)
    before = named_file_state(app)
    target = S.work / "t10-lock-target"
    target.write_text("not a lock\n")
    (app / ".payload.lock").symlink_to(target)
    wrapper = S.wrapper_copy("app", tag="t10-app-lock")
    log_dir = S.new_logdir("t10-app-lock")
    cert_log = S.new_logdir("t10-app-lock-cert")
    env = S.env(home, tmpdir=S.new_tmp("t10-app-lock"), java_log=log_dir,
                cert_log=cert_log,
                cert_state=S.work / "cert-state-t10-app-lock")
    result = S.run_wrapper(wrapper, env=env, cwd=home, timeout=20)
    check("T10 app symlinked payload lock rejected before Java",
          result.rc == 1 and not result.timed_out
          and "Refusing symlinked lock file" in result.err
          and S.java_record(log_dir, "app") is None
          and S.cert_records(cert_log) == []
          and named_file_state(app) == before
          and target.read_text() == "not a lock\n",
          f"rc={result.rc} err={result.err!r}")

    for lock_name, tag in ((".setup.lock", "t10-setup-lock"), (".payload.lock", "t10-setup-payload-lock")):
        home = S.new_home(tag)
        app = S.prep_state(home, S.jars)
        before = named_file_state(app)
        target = S.work / f"{tag}-target"
        target.write_text("not a lock\n")
        (app / lock_name).symlink_to(target)
        wrapper = S.wrapper_copy("setup", tag=tag, certutil=True)
        log_dir = S.new_logdir(tag)
        cert_log = S.new_logdir(tag + "-cert")
        env = S.env(home, tmpdir=S.new_tmp(tag), java_log=log_dir,
                    cert_state=S.work / f"cert-state-{tag}", cert_log=cert_log)
        result = S.run_wrapper(wrapper, env=env, cwd=home, timeout=20)
        check(f"T10 setup symlinked {lock_name} rejected before Java/certutil",
              result.rc == 1 and not result.timed_out
              and "Refusing symlinked lock file" in result.err
              and S.java_record(log_dir, "configurator") is None
              and S.cert_records(cert_log) == []
              and named_file_state(app) == before
              and target.read_text() == "not a lock\n",
              f"rc={result.rc} err={result.err!r}")

    # App-only cd failure via BASH_ENV hook that removes APP_DIR at top-level cd.
    hook_text = (
        "# Test hook: remove APP_DIR before the top-level app cd.\n"
        "cd() {\n"
        '  local target="${1:-}"\n'
        '  if [ "${BASH_SUBSHELL:-0}" -eq 0 ] && [ -n "${APP_DIR:-}" ] && [ "$target" = "$APP_DIR" ]; then\n'
        '    rm -rf -- "$APP_DIR"\n'
        "  fi\n"
        '  builtin cd "$@"\n'
        "}\n"
    )
    case = run_prep_fault(
        S, "t10-app-cd", "app", command=None, target=None,
        bash_env_hook=hook_text,
    )
    result = case.result
    check("T10 app cd failure via hook exits nonzero without Java and no trusted marker",
          result.rc == 1 and not result.timed_out
          and f"Failed to enter AutoFirma directory: {case.app}" in result.err
          and S.java_record(case.log_dir, "app") is None
          and not case.app.exists()
          and not (case.app / ".nix-version").exists(),
          f"rc={result.rc} err={result.err!r}")


def test_t11(S):
    # Fresh staging failure leaves no trusted marker.
    home = S.new_home("t11-fresh-staging")
    wrapper = S.wrapper_copy("app", tag="t11-fresh-staging", fixture_store=S.fixture_b)
    log_dir = S.new_logdir("t11-fresh-staging")
    cert_log = S.new_logdir("t11-fresh-staging-cert")
    fault_dir = S.make_fault_dir("t11-fresh-staging", "cp")
    env = S.env(home, tmpdir=S.new_tmp("t11-fresh-staging"), java_log=log_dir,
                cert_log=cert_log, fault_dir=fault_dir,
                extra={"FAULT_TARGET_SUBSTR": "/stage/autofirma.jar"})
    result = S.run_wrapper(wrapper, env=env, cwd=home, timeout=20)
    app = S.app_dir(home)
    check("T11 fresh staging failure leaves no trusted marker or Java",
          result.rc == 1 and not result.timed_out
          and "Failed to stage payload file" in result.err
          and not (app / ".nix-version").exists()
          and S.java_record(log_dir, "app") is None,
          f"rc={result.rc} err={result.err!r}")

    # Staging failure with previous trusted A preserves A and does not write marker.
    home = S.new_home("t11-stage-prev")
    app = S.prep_state(home, S.fixture_a)
    before = named_file_state(app)
    wrapper = S.wrapper_copy("app", tag="t11-stage-prev", fixture_store=S.fixture_b)
    log_dir = S.new_logdir("t11-stage-prev")
    fault_dir = S.make_fault_dir("t11-stage-prev", "cp")
    env = S.env(home, tmpdir=S.new_tmp("t11-stage-prev"), java_log=log_dir,
                fault_dir=fault_dir,
                extra={"FAULT_TARGET_SUBSTR": "/stage/autofirma.jar"})
    result = S.run_wrapper(wrapper, env=env, cwd=home, timeout=20)
    check("T11 staging failure preserves previous payload and marker byte-exact",
          result.rc == 1 and not result.timed_out
          and "Failed to stage payload file" in result.err
          and named_file_state(app) == before
          and S.java_record(log_dir, "app") is None
          and not list(app.glob(".autofirma-txn.*")),
          f"rc={result.rc} err={result.err!r} before={before} after={named_file_state(app)}")

    # Publication payload mv failure rolls back previous A exactly.
    for tag, command, target_sub, expected_err in (
        ("t11-mv-payload", "mv", "/stage/autofirma.jar", "Failed to replace AutoFirma payload file"),
        ("t11-mv-marker", "mv", "/.nix-version.tmp", "Failed to publish version marker"),
        ("t11-chmod-marker", "chmod", "/.nix-version.tmp", "Failed to set permissions on temporary version marker"),
    ):
        home = S.new_home(tag)
        app = S.prep_state(home, S.fixture_a)
        before = named_file_state(app)
        marker_before = (app / ".nix-version").read_bytes()
        wrapper = S.wrapper_copy("app", tag=tag, fixture_store=S.fixture_b)
        log_dir = S.new_logdir(tag)
        fault_dir = S.make_fault_dir(tag, command)
        env = S.env(home, tmpdir=S.new_tmp(tag), java_log=log_dir,
                    fault_dir=fault_dir,
                    extra={"FAULT_TARGET_SUBSTR": target_sub})
        result = S.run_wrapper(wrapper, env=env, cwd=home, timeout=20)
        marker_after = (app / ".nix-version").read_bytes() if (app / ".nix-version").exists() else b""
        check(f"T11 publication failure ({tag}) restores byte-exact payload and two-line marker",
              result.rc == 1 and not result.timed_out
              and expected_err in result.err
              and named_file_state(app) == before
              and marker_after == marker_before
              and len(marker_after.splitlines()) == 2
              and b"\n" in marker_after[:-1]
              and S.java_record(log_dir, "app") is None
              and not list(app.glob(".autofirma-txn.*")),
              f"rc={result.rc} err={result.err!r} marker={marker_after!r}")

    # Payload updates preserve unrelated files.
    home = S.new_home("t11-obsolete")
    app = S.prep_state(home, S.fixture_a)
    (app / "obsolete-file.txt").write_text("obsolete fixture\n")
    wrapper = S.wrapper_copy("app", tag="t11-obsolete", fixture_store=S.fixture_b)
    log_dir = S.new_logdir("t11-obsolete")
    env = S.env(home, tmpdir=S.new_tmp("t11-obsolete"), java_log=log_dir)
    result = S.run_wrapper(wrapper, env=env, cwd=home, timeout=20)
    marker_b = S.marker_bytes(S.fixture_b)
    check("T11 same-version payload update success keeps documented obsolete file (deferred cleanup)",
          result.rc == 0 and not result.timed_out
          and (app / "autofirma.jar").read_bytes() == (S.store_dir(S.fixture_b) / "autofirma.jar").read_bytes()
          and (app / ".nix-version").read_bytes() == marker_b
          and (app / "obsolete-file.txt").read_text() == "obsolete fixture\n",
          f"rc={result.rc} err={result.err!r}")
    print("[i] NOTE: obsolete-file cleanup is a documented deferred non-goal", flush=True)


def test_t12(S):
    # A/A apps: both enter Java while the first is retained.
    barrier = S.work / "barrier-t12-aa"
    barrier.mkdir(parents=True, exist_ok=True)
    home = S.new_home("t12-aa")
    wrapper = S.wrapper_copy("app", tag="t12-aa", fixture_store=S.fixture_a)
    log1 = S.new_logdir("t12-aa-1")
    log2 = S.new_logdir("t12-aa-2")
    env1 = S.env(home, tmpdir=S.new_tmp("t12-aa-1"), java_log=log1,
                 extra={"JAVA_SHIM_BARRIER_DIR": str(barrier),
                        "JAVA_SHIM_ID": "first"})
    env2 = S.env(home, tmpdir=S.new_tmp("t12-aa-2"), java_log=log2,
                 extra={"JAVA_SHIM_BARRIER_DIR": str(barrier),
                        "JAVA_SHIM_ID": "second"})
    p1 = S.spawn_wrapper(wrapper, env=env1, cwd=home)
    check("T12 A/A first app reaches Java barrier",
          S.wait_file(barrier / "first.started", 15) and p1.poll() is None)
    p2 = S.spawn_wrapper(wrapper, env=env2, cwd=home)
    both_started = S.wait_file(barrier / "second.started", 10)
    check("T12 A/A second app enters Java while first is retained",
          both_started and p1.poll() is None and p2.poll() is None,
          f"p1={p1.poll()} p2={p2.poll()}")
    (barrier / "first.release").write_text("release\n")
    (barrier / "second.release").write_text("release\n")
    r1 = S.finish_proc(p1, timeout=20, name="T12 A/A first")
    r2 = S.finish_proc(p2, timeout=20, name="T12 A/A second")
    app = S.app_dir(home)
    marker_a = S.marker_bytes(S.fixture_a)
    rec1 = S.java_record(log1, "app")
    rec2 = S.java_record(log2, "app")
    jar_a_hash = sha256_file(S.store_dir(S.fixture_a) / "autofirma.jar")
    check("T12 A/A both exit 0 with consistent final payload/marker and A JAR hashes",
          r1.rc == 0 and r2.rc == 0 and not r1.timed_out and not r2.timed_out
          and named_file_state(app) == {
              "autofirma.jar": (0o600, sha256_file(S.store_dir(S.fixture_a) / "autofirma.jar")),
              "autofirmaConfigurador.jar": (0o600, sha256_file(S.store_dir(S.fixture_a) / "autofirmaConfigurador.jar")),
              "Autofirma.png": (0o600, sha256_file(S.store_dir(S.fixture_a) / "Autofirma.png")),
              ".nix-version": (0o600, sha256_bytes(marker_a)),
          }
          and rec1 is not None and rec2 is not None
          and rec1["hash_after"] == jar_a_hash and rec2["hash_after"] == jar_a_hash,
          f"r1={r1.rc} r2={r2.rc} state={named_file_state(app)}")

    # A/B apps: second reaches flock, no Java until first releases lock.
    barrier = S.work / "barrier-t12-ab"
    barrier.mkdir(parents=True, exist_ok=True)
    home = S.new_home("t12-ab")
    wrapper_a = S.wrapper_copy("app", tag="t12-ab-a", fixture_store=S.fixture_a)
    wrapper_b = S.wrapper_copy("app", tag="t12-ab-b", fixture_store=S.fixture_b)
    log_a = S.new_logdir("t12-ab-a")
    log_b = S.new_logdir("t12-ab-b")
    env_a = S.env(home, tmpdir=S.new_tmp("t12-ab-a"), java_log=log_a,
                  extra={"JAVA_SHIM_BARRIER_DIR": str(barrier),
                         "JAVA_SHIM_ID": "a"})
    env_b = S.env(home, tmpdir=S.new_tmp("t12-ab-b"), java_log=log_b)
    pa = S.spawn_wrapper(wrapper_a, env=env_a, cwd=home)
    check("T12 A/B first A app reaches Java barrier",
          S.wait_file(barrier / "a.started", 15) and pa.poll() is None)
    pb = S.spawn_wrapper(wrapper_b, env=env_b, cwd=home)
    time.sleep(1.0)
    blocked_b = pb.poll() is None and S.java_record(log_b, "app") is None
    check("T12 A/B second B app blocks before Java while A lock held", blocked_b,
          f"pb_poll={pb.poll()} java_b={S.java_record(log_b, 'app')}")
    (barrier / "a.release").write_text("release\n")
    ra = S.finish_proc(pa, timeout=20, name="T12 A/B first")
    rb = S.finish_proc(pb, timeout=20, name="T12 A/B second")
    rec_b = S.java_record(log_b, "app")
    marker_b = S.marker_bytes(S.fixture_b)
    jar_a_hash = sha256_file(S.store_dir(S.fixture_a) / "autofirma.jar")
    jar_b_hash = sha256_file(S.store_dir(S.fixture_b) / "autofirma.jar")
    rec_a = S.java_record(log_a, "app")
    check("T12 A/B second reaches Java after release and final state is B",
          ra.rc == 0 and rb.rc == 0 and not ra.timed_out and not rb.timed_out
          and rec_a is not None and rec_a["hash_after"] == jar_a_hash
          and rec_b is not None and rec_b["hash_after"] == jar_b_hash
          and (S.app_dir(home) / "autofirma.jar").read_bytes()
              == (S.store_dir(S.fixture_b) / "autofirma.jar").read_bytes()
          and (S.app_dir(home) / ".nix-version").read_bytes() == marker_b,
          f"ra={ra.rc} rb={rb.rc} rec_a={rec_a} rec_b={rec_b} err_b={rb.err!r}")

    # setup+setup: second does not enter Java/certutil while first holds setup lock.
    barrier = S.work / "barrier-t12-ss"
    barrier.mkdir(parents=True, exist_ok=True)
    home = S.new_home("t12-ss")
    app = S.prep_state(home, S.fixture_a)
    S.place_ca(home, "canonical")
    S.make_fake_store(home / ".mozilla" / "firefox" / "profiles" / "p")
    wrapper = S.wrapper_copy("setup", tag="t12-ss", fixture_store=S.fixture_a, certutil=True)
    log1 = S.new_logdir("t12-ss-1")
    certlog1 = S.new_logdir("t12-ss-cert1")
    log2 = S.new_logdir("t12-ss-2")
    certlog2 = S.new_logdir("t12-ss-cert2")
    state = S.work / "t12-ss-cert-state"
    state.mkdir(parents=True, exist_ok=True)
    env1 = S.env(home, tmpdir=S.new_tmp("t12-ss-1"), java_log=log1,
                 cert_state=state, cert_log=certlog1,
                 extra={"CERTUTIL_BARRIER_DIR": str(barrier),
                        "CERTUTIL_BARRIER_ID": "nss1"})
    env2 = S.env(home, tmpdir=S.new_tmp("t12-ss-2"), java_log=log2,
                 cert_state=state, cert_log=certlog2)
    p1 = S.spawn_wrapper(wrapper, env=env1, cwd=home)
    check("T12 setup+setup first setup reaches NSS barrier",
          S.wait_file(barrier / "nss1.started", 15) and p1.poll() is None)
    p2 = S.spawn_wrapper(wrapper, env=env2, cwd=home)
    time.sleep(1.0)
    second_blocked = (
        p2.poll() is None
        and S.java_record(log2, "configurator") is None
        and S.cert_records(certlog2) == []
    )
    check("T12 setup+setup second setup waits on setup lock and does not enter Java/NSS",
          second_blocked,
          f"poll={p2.poll()} java={S.java_record(log2, 'configurator')} cert={S.cert_records(certlog2)}")
    (barrier / "nss1.release").write_text("release\n")
    r1 = S.finish_proc(p1, timeout=25, name="T12 setup+setup first")
    r2 = S.finish_proc(p2, timeout=25, name="T12 setup+setup second")
    marker_a = S.marker_bytes(S.fixture_a)
    check("T12 setup+setup both exit 0 and final payload/marker remain A",
          r1.rc == 0 and r2.rc == 0 and not r1.timed_out and not r2.timed_out
          and (app / "autofirma.jar").read_bytes() == (S.store_dir(S.fixture_a) / "autofirma.jar").read_bytes()
          and (app / "autofirmaConfigurador.jar").read_bytes() == (S.store_dir(S.fixture_a) / "autofirmaConfigurador.jar").read_bytes()
          and (app / "Autofirma.png").read_bytes() == (S.store_dir(S.fixture_a) / "Autofirma.png").read_bytes()
          and (app / ".nix-version").read_bytes() == marker_a,
          f"r1={r1.rc} r2={r2.rc} err1={r1.err!r} err2={r2.err!r}")

    # setup+app handoff: configurator inherits fd9; setup closes fd9 after configurator
    # and app enters while setup is retained in NSS.
    barrier = S.work / "barrier-t12-sa"
    barrier.mkdir(parents=True, exist_ok=True)
    home = S.new_home("t12-sa")
    app = S.prep_state(home, S.fixture_a)
    S.place_ca(home, "canonical")
    S.make_fake_store(home / ".mozilla" / "firefox" / "profiles" / "p")
    wrapper_setup = S.wrapper_copy("setup", tag="t12-sa-setup", fixture_store=S.fixture_a, certutil=True)
    wrapper_app = S.wrapper_copy("app", tag="t12-sa-app", fixture_store=S.fixture_a)
    log_setup = S.new_logdir("t12-sa-setup")
    log_app = S.new_logdir("t12-sa-app")
    certlog = S.new_logdir("t12-sa-cert")
    state = S.work / "t12-sa-cert-state"
    state.mkdir(parents=True, exist_ok=True)
    env_setup = S.env(home, tmpdir=S.new_tmp("t12-sa-setup"), java_log=log_setup,
                      cert_state=state, cert_log=certlog,
                      extra={"JAVA_SHIM_BARRIER_DIR": str(barrier),
                             "JAVA_SHIM_ID": "cfg",
                             "CERTUTIL_BARRIER_DIR": str(barrier),
                             "CERTUTIL_BARRIER_ID": "nss"})
    env_app = S.env(home, tmpdir=S.new_tmp("t12-sa-app"), java_log=log_app,
                    extra={"JAVA_SHIM_BARRIER_DIR": str(barrier),
                           "JAVA_SHIM_ID": "app"})
    psetup = S.spawn_wrapper(wrapper_setup, env=env_setup, cwd=home)
    cfg_started = S.wait_file(barrier / "cfg.started", 15)
    cfg_rec = S.java_record(log_setup, "configurator")
    fd9_during_cfg = (Path("/proc") / str(psetup.pid) / "fd" / "9").exists()
    check("T12 setup+app configurator inherits payload lock fd9",
          cfg_started and cfg_rec is not None and "fd9=open" in cfg_rec["fds"]
          and fd9_during_cfg,
          f"cfg_rec={cfg_rec} fd9_proc={fd9_during_cfg}")
    (barrier / "cfg.release").write_text("release\n")
    nss_started = S.wait_file(barrier / "nss.started", 15)
    fd9_after_cfg = (Path("/proc") / str(psetup.pid) / "fd" / "9").exists()
    check("T12 setup+app setup closes payload lock fd9 after configurator and reaches NSS",
          nss_started and psetup.poll() is None and not fd9_after_cfg,
          f"nss_started={nss_started} poll={psetup.poll()} fd9={fd9_after_cfg}")
    papp = S.spawn_wrapper(wrapper_app, env=env_app, cwd=home)
    app_started = S.wait_file(barrier / "app.started", 15)
    check("T12 setup+app app enters Java while setup is still in NSS work",
          app_started and psetup.poll() is None and papp.poll() is None,
          f"app_started={app_started} psetup={psetup.poll()} papp={papp.poll()}")
    (barrier / "app.release").write_text("release\n")
    (barrier / "nss.release").write_text("release\n")
    rapp = S.finish_proc(papp, timeout=20, name="T12 setup+app app")
    rsetup = S.finish_proc(psetup, timeout=25, name="T12 setup+app setup")
    marker_a = S.marker_bytes(S.fixture_a)
    check("T12 setup+app final payload/marker consistent and both exit 0",
          rapp.rc == 0 and rsetup.rc == 0 and not rapp.timed_out and not rsetup.timed_out
          and (app / "autofirma.jar").read_bytes() == (S.store_dir(S.fixture_a) / "autofirma.jar").read_bytes()
          and (app / "autofirmaConfigurador.jar").read_bytes() == (S.store_dir(S.fixture_a) / "autofirmaConfigurador.jar").read_bytes()
          and (app / "Autofirma.png").read_bytes() == (S.store_dir(S.fixture_a) / "Autofirma.png").read_bytes()
          and (app / ".nix-version").read_bytes() == marker_a,
          f"app={rapp.rc} setup={rsetup.rc} err_app={rapp.err!r} err_setup={rsetup.err!r}")


def setup_case_env(S, tag, home, extra_env=None):
    log_dir = S.new_logdir(tag)
    cert_log = S.new_logdir(tag + "-cert")
    cert_state = S.work / f"cert-state-{tag}"
    cert_state.mkdir(parents=True, exist_ok=True)
    tmp = S.new_tmp(tag)
    env = S.env(
        home, tmpdir=tmp, java_log=log_dir, cert_state=cert_state,
        cert_log=cert_log, extra=extra_env,
    )
    return env, log_dir, cert_log, cert_state, tmp


def test_t17(S):
    cases = [
        ("t17-canonical-wins", {"Autofirma_ROOT.cer": "canonical",
                                "autofirma_ROOT.cer": "lower",
                                "AutoFirma_ROOT.cer": "mixed"}, "canonical"),
        ("t17-canonical-only", {"Autofirma_ROOT.cer": "canonical"}, "canonical"),
        ("t17-lower-wins", {"autofirma_ROOT.cer": "lower",
                            "AutoFirma_ROOT.cer": "mixed"}, "lower"),
        ("t17-mixed-only", {"AutoFirma_ROOT.cer": "mixed"}, "mixed"),
    ]
    for tag, ca_map, expected in cases:
        home = S.new_home(tag)
        S.prep_state(home, S.fixture_a)
        for fname, ca in ca_map.items():
            S.place_ca(home, ca, fname)
        store = S.make_fake_store(home / ".pki" / "nssdb")
        before_store = snapshot_tree(store)
        wrapper = S.wrapper_copy("setup", tag=tag, fixture_store=S.fixture_a, certutil=True)
        env, log_dir, cert_log, _, _ = setup_case_env(S, tag, home)
        result = S.run_wrapper(wrapper, env=env, cwd=home, timeout=20)
        recs = S.cert_records(cert_log)
        a_recs = [r for r in recs if r["op"] == "A"]
        expected_hash = S.cas[expected][1]
        candidate_paths = {str(S.app_dir(home) / name) for name in ca_map}
        check(f"T17 ({tag}) canonical precedence imports expected CA and snapshot hash",
              result.rc == 0 and not result.timed_out
              and len(a_recs) == 1
              and a_recs[0]["db"] == str(store)
              and a_recs[0]["import_hash"] == expected_hash
              and a_recs[0]["import_path"] not in candidate_paths
              and a_recs[0]["nick"] == "SocketAutoFirma"
              and a_recs[0]["trust"] == "C,,"
              and snapshot_tree(store) == before_store,
              f"rc={result.rc} err={result.err!r} A={a_recs} expected={expected_hash}")

    tag = "t17-invalid-canonical"
    home = S.new_home(tag)
    app = S.prep_state(home, S.fixture_a)
    S.place_ca(home, "canonical", "Autofirma_ROOT.cer")
    (app / "Autofirma_ROOT.cer").write_bytes(b"not a DER certificate\n")
    S.place_ca(home, "lower", "autofirma_ROOT.cer")
    S.place_ca(home, "mixed", "AutoFirma_ROOT.cer")
    store = S.make_fake_store(home / ".pki" / "nssdb")
    before_store = snapshot_tree(store)
    wrapper = S.wrapper_copy("setup", tag=tag, fixture_store=S.fixture_a, certutil=True)
    env, log_dir, cert_log, cert_state, tmp = setup_case_env(S, tag, home)
    result = S.run_wrapper(wrapper, env=env, cwd=home, timeout=20)
    check("T17 invalid canonical fails without fallback or certutil import",
          result.rc == 1 and not result.timed_out
          and f"[-] Invalid DER root certificate: {app}/Autofirma_ROOT.cer" in result.err
          and S.cert_records(cert_log) == []
          and snapshot_tree(store) == before_store
          and S.java_record(log_dir, "configurator") is not None,
          f"rc={result.rc} err={result.err!r} cert={S.cert_records(cert_log)}")


def test_t18(S):
    # Missing CA.
    tag = "t18-missing"
    home = S.new_home(tag)
    app = S.prep_state(home, S.fixture_a)
    S.make_fake_store(home / ".pki" / "nssdb")
    before_store = snapshot_tree(home / ".pki" / "nssdb")
    wrapper = S.wrapper_copy("setup", tag=tag, fixture_store=S.fixture_a, certutil=True)
    env, log_dir, cert_log, _, tmp = setup_case_env(S, tag, home)
    result = S.run_wrapper(wrapper, env=env, cwd=home, timeout=20)
    check("T18 missing CA fails with exact diagnostic, no certutil and no temp",
          result.rc == 1 and not result.timed_out
          and f"[-] Missing AutoFirma root certificate in: {app}" in result.err
          and S.cert_records(cert_log) == []
          and snapshot_tree(home / ".pki" / "nssdb") == before_store
          and list(tmp.iterdir()) == [],
          f"rc={result.rc} err={result.err!r} tmp={list(tmp.iterdir())}")

    # Zero targets with absent roots and empty .pki/nssdb.
    tag = "t18-zero"
    home = S.new_home(tag)
    S.prep_state(home, S.fixture_a)
    S.place_ca(home, "canonical")
    pki = home / ".pki" / "nssdb"
    pki.mkdir(parents=True, mode=0o700)
    wrapper = S.wrapper_copy("setup", tag=tag, fixture_store=S.fixture_a, certutil=True)
    env, log_dir, cert_log, cert_state, tmp = setup_case_env(S, tag, home)
    result = S.run_wrapper(wrapper, env=env, cwd=home, timeout=20)
    check("T18 zero targets roots absent/pki empty fails rc1 and creates no SQL",
          result.rc == 1 and not result.timed_out
          and "[-] No supported NSS databases found" in result.err
          and "Failed to traverse Firefox profile root" not in result.err
          and S.cert_records(cert_log) == []
          and not list(home.rglob("cert9.db"))
          and list(pki.iterdir()) == []
          and list(tmp.iterdir()) == [],
          f"rc={result.rc} err={result.err!r} cert9={list(home.rglob('cert9.db'))} tmp={list(tmp.iterdir())}")

    # DBM-only Firefox and .pki/nssdb.
    for tag, rel in (
        ("t18-dbm-firefox", ".mozilla/firefox/profiles/dbm"),
        ("t18-dbm-pki", ".pki/nssdb"),
    ):
        home = S.new_home(tag)
        S.prep_state(home, S.fixture_a)
        S.place_ca(home, "canonical")
        dbm_dir = home / rel
        dbm_dir.mkdir(parents=True, mode=0o700)
        cert8 = dbm_dir / "cert8.db"
        cert8.write_bytes(b"fake legacy dbm cert8")
        cert8.chmod(0o600)
        before_dbm = snapshot_tree(dbm_dir)
        wrapper = S.wrapper_copy("setup", tag=tag, fixture_store=S.fixture_a, certutil=True)
        env, log_dir, cert_log, cert_state, tmp = setup_case_env(S, tag, home)
        result = S.run_wrapper(wrapper, env=env, cwd=home, timeout=20)
        check(f"T18 DBM-only ({tag}) warns exactly, fails no-target rc1 and creates no cert9.db",
              result.rc == 1 and not result.timed_out
              and "[*] Legacy NSS DBM database is unsupported; skipping." in result.err
              and "[-] No supported NSS databases found" in result.err
              and S.cert_records(cert_log) == []
              and not list(home.rglob("cert9.db"))
              and snapshot_tree(dbm_dir) == before_dbm,
              f"rc={result.rc} err={result.err!r} cert9={list(home.rglob('cert9.db'))}")

    # Invalid canonical.
    tag = "t18-invalid-canonical"
    home = S.new_home(tag)
    app = S.prep_state(home, S.fixture_a)
    S.place_ca(home, "canonical")
    (app / "Autofirma_ROOT.cer").write_bytes(b"garbage\n")
    S.make_fake_store(home / ".pki" / "nssdb")
    store_before = snapshot_tree(home / ".pki" / "nssdb")
    wrapper = S.wrapper_copy("setup", tag=tag, fixture_store=S.fixture_a, certutil=True)
    env, log_dir, cert_log, cert_state, tmp = setup_case_env(S, tag, home)
    result = S.run_wrapper(wrapper, env=env, cwd=home, timeout=20)
    check("T18 invalid canonical fails rc1 without certutil mutation or temp",
          result.rc == 1 and not result.timed_out
          and f"[-] Invalid DER root certificate: {app}/Autofirma_ROOT.cer" in result.err
          and S.cert_records(cert_log) == []
          and snapshot_tree(home / ".pki" / "nssdb") == store_before
          and list(tmp.iterdir()) == [],
          f"rc={result.rc} err={result.err!r} tmp={list(tmp.iterdir())}")

    # Traversal failure vs absent root.
    tag = "t18-traversal"
    home = S.new_home(tag)
    S.prep_state(home, S.fixture_a)
    S.place_ca(home, "canonical")
    root = home / ".config" / "mozilla" / "firefox"
    root.mkdir(parents=True, mode=0o700)
    wrapper = S.wrapper_copy("setup", tag=tag, fixture_store=S.fixture_a, certutil=True)
    env, log_dir, cert_log, cert_state, tmp = setup_case_env(S, tag, home)
    fault_dir = S.make_fault_dir(
        tag, "find", real_command=str(Path(S.findutils) / "find")
    )
    env["FAULT_TARGET_SUBSTR"] = str(root)
    env["PATH"] = str(fault_dir) + os.pathsep + env["PATH"]
    result = S.run_wrapper(wrapper, env=env, cwd=home, timeout=20)
    check("T18 traversal failure is distinct from absent root and fails rc1",
          result.rc == 1 and not result.timed_out
          and f"[-] Failed to traverse Firefox profile root: {root}" in result.err
          and S.cert_records(cert_log) == []
          and not list(home.rglob("cert9.db")),
          f"rc={result.rc} err={result.err!r}")


def test_t19(S):
    # NUL-safe profile paths: spaces, newline, trailing spaces, globs.
    tag = "t19-paths"
    home = S.new_home(tag)
    S.prep_state(home, S.fixture_a)
    S.place_ca(home, "canonical")
    root = home / ".mozilla" / "firefox"
    names = [
        "profile with space",
        "profile\nnewline",
        "profile trailing   ",
        "profile * ? [glob]",
    ]
    expected = []
    for name in names:
        p = root / "profiles" / name
        S.make_fake_store(p)
        expected.append(str(p))
    before = snapshot_tree(root)
    wrapper = S.wrapper_copy("setup", tag=tag, fixture_store=S.fixture_a, certutil=True)
    env, _, cert_log, _, _ = setup_case_env(S, tag, home)
    result = S.run_wrapper(wrapper, env=env, cwd=home, timeout=20)
    a_recs = [r for r in S.cert_records(cert_log) if r["op"] == "A"]
    check("T19 NUL-safe discovery imports spaced/newline/trailing/glob profiles",
          result.rc == 0 and not result.timed_out
          and sorted(r["db"] for r in a_recs) == sorted(expected)
          and all(r["import_hash"] == S.cas["canonical"][1] for r in a_recs)
          and not (root / "cert9.db").exists()
          and not (root / "profiles" / "cert9.db").exists()
          and snapshot_tree(root) == before,
          f"rc={result.rc} err={result.err!r} got={[r['db'] for r in a_recs]} expected={expected}")

    # Custom XDG_CONFIG_HOME.
    tag = "t19-xdg-custom"
    home = S.new_home(tag)
    S.prep_state(home, S.fixture_a)
    S.place_ca(home, "canonical")
    custom_base = home / "custom-config"
    store = S.make_fake_store(custom_base / "mozilla" / "firefox" / "profiles" / "custom")
    wrapper = S.wrapper_copy("setup", tag=tag, fixture_store=S.fixture_a, certutil=True)
    env, log_dir, cert_log, cert_state, tmp = setup_case_env(
        S, tag, home, extra_env={"XDG_CONFIG_HOME": str(custom_base)}
    )
    result = S.run_wrapper(wrapper, env=env, cwd=home, timeout=20)
    a_recs = [r for r in S.cert_records(cert_log) if r["op"] == "A"]
    check("T19 custom XDG_CONFIG_HOME store is discovered",
          result.rc == 0 and [r["db"] for r in a_recs] == [str(store)],
          f"rc={result.rc} err={result.err!r} A={a_recs}")

    # XDG empty and relative values fall back to $HOME/.config.
    for tag, value in (("t19-xdg-empty", ""), ("t19-xdg-relative", "relative-xdg")):
        home = S.new_home(tag)
        S.prep_state(home, S.fixture_a)
        S.place_ca(home, "canonical")
        fallback = S.make_fake_store(home / ".config" / "mozilla" / "firefox" / "profiles" / "fallback")
        decoy = None
        if value:
            decoy = S.make_fake_store(home / value / "mozilla" / "firefox" / "profiles" / "decoy")
        wrapper = S.wrapper_copy("setup", tag=tag, fixture_store=S.fixture_a, certutil=True)
        env, log_dir, cert_log, cert_state, tmp = setup_case_env(
            S, tag, home, extra_env={"XDG_CONFIG_HOME": value}
        )
        result = S.run_wrapper(wrapper, env=env, cwd=home, timeout=20)
        a_recs = [r for r in S.cert_records(cert_log) if r["op"] == "A"]
        check(f"T19 XDG_CONFIG_HOME {value!r} falls back to HOME/.config",
              result.rc == 0 and [r["db"] for r in a_recs] == [str(fallback)]
              and (decoy is None or all(r["db"] != str(decoy) for r in a_recs)),
              f"rc={result.rc} err={result.err!r} A={a_recs}")

    # Traditional root with custom XDG set but empty.
    tag = "t19-traditional"
    home = S.new_home(tag)
    S.prep_state(home, S.fixture_a)
    S.place_ca(home, "canonical")
    trad = S.make_fake_store(home / ".mozilla" / "firefox" / "profiles" / "trad")
    wrapper = S.wrapper_copy("setup", tag=tag, fixture_store=S.fixture_a, certutil=True)
    env, log_dir, cert_log, cert_state, tmp = setup_case_env(
        S, tag, home, extra_env={"XDG_CONFIG_HOME": str(home / "empty-xdg")}
    )
    result = S.run_wrapper(wrapper, env=env, cwd=home, timeout=20)
    a_recs = [r for r in S.cert_records(cert_log) if r["op"] == "A"]
    check("T19 traditional ~/.mozilla/firefox profile is discovered",
          result.rc == 0 and [r["db"] for r in a_recs] == [str(trad)],
          f"rc={result.rc} err={result.err!r} A={a_recs}")

    # .pki/nssdb exact path only, no recursion into nested store.
    tag = "t19-pki-exact"
    home = S.new_home(tag)
    S.prep_state(home, S.fixture_a)
    S.place_ca(home, "canonical")
    pki = S.make_fake_store(home / ".pki" / "nssdb")
    nested = S.make_fake_store(home / ".pki" / "nssdb" / "sub")
    nested_before = snapshot_tree(nested)
    wrapper = S.wrapper_copy("setup", tag=tag, fixture_store=S.fixture_a, certutil=True)
    env, log_dir, cert_log, cert_state, tmp = setup_case_env(S, tag, home)
    result = S.run_wrapper(wrapper, env=env, cwd=home, timeout=20)
    a_recs = [r for r in S.cert_records(cert_log) if r["op"] == "A"]
    check("T19 .pki/nssdb exact store imported and nested store not recursive",
          result.rc == 0
          and [r["db"] for r in a_recs] == [str(pki)]
          and snapshot_tree(nested) == nested_before
          and not (home / ".pki" / "cert9.db").exists(),
          f"rc={result.rc} err={result.err!r} A={a_recs}")

    # Dedupe same dev:ino across XDG and traditional path via symlinked parent.
    tag = "t19-dedupe"
    home = S.new_home(tag)
    S.prep_state(home, S.fixture_a)
    S.place_ca(home, "canonical")
    store = S.make_fake_store(home / ".config" / "mozilla" / "firefox" / "profiles" / "same")
    (home / ".mozilla").symlink_to(home / ".config")
    wrapper = S.wrapper_copy("setup", tag=tag, fixture_store=S.fixture_a, certutil=True)
    env, log_dir, cert_log, cert_state, tmp = setup_case_env(S, tag, home)
    result = S.run_wrapper(wrapper, env=env, cwd=home, timeout=20)
    a_recs = [r for r in S.cert_records(cert_log) if r["op"] == "A"]
    check("T19 same dev:ino store is deduplicated across roots",
          result.rc == 0 and len(a_recs) == 1
          and a_recs[0]["db"] in {str(store), str(home / ".mozilla" / "firefox" / "profiles" / "same")},
          f"rc={result.rc} err={result.err!r} A={a_recs}")

    # Symlinked root is skipped with warning; another real target succeeds.
    tag = "t19-symlink-root"
    home = S.new_home(tag)
    S.prep_state(home, S.fixture_a)
    S.place_ca(home, "canonical")
    external = S.make_fake_store(home / "external-root" / "profiles" / "p")
    ext_before = snapshot_tree(external)
    xdg_root = home / ".config" / "mozilla" / "firefox"
    xdg_root.parent.mkdir(parents=True, exist_ok=True)
    xdg_root.symlink_to(home / "external-root")
    pki = S.make_fake_store(home / ".pki" / "nssdb")
    wrapper = S.wrapper_copy("setup", tag=tag, fixture_store=S.fixture_a, certutil=True)
    env, log_dir, cert_log, cert_state, tmp = setup_case_env(S, tag, home)
    result = S.run_wrapper(wrapper, env=env, cwd=home, timeout=20)
    a_recs = [r for r in S.cert_records(cert_log) if r["op"] == "A"]
    check("T19 symlinked Firefox root skipped with warning and not imported",
          result.rc == 0
          and f"[*] Skipping symlinked Firefox profile root: {xdg_root}" in result.err
          and [r["db"] for r in a_recs] == [str(pki)]
          and snapshot_tree(external) == ext_before,
          f"rc={result.rc} err={result.err!r} A={a_recs}")

    # Symlinked profile directory is not traversed.
    tag = "t19-symlink-dir"
    home = S.new_home(tag)
    S.prep_state(home, S.fixture_a)
    S.place_ca(home, "canonical")
    external = S.make_fake_store(home / "external-profile")
    ext_before = snapshot_tree(external)
    root = home / ".mozilla" / "firefox" / "profiles"
    root.mkdir(parents=True, mode=0o700)
    (root / "linked").symlink_to(external)
    wrapper = S.wrapper_copy("setup", tag=tag, fixture_store=S.fixture_a, certutil=True)
    env, log_dir, cert_log, cert_state, tmp = setup_case_env(S, tag, home)
    result = S.run_wrapper(wrapper, env=env, cwd=home, timeout=20)
    check("T19 symlinked profile directory is skipped and not imported",
          result.rc == 1 and not result.timed_out
          and "[-] No supported NSS databases found" in result.err
          and S.cert_records(cert_log) == []
          and snapshot_tree(external) == ext_before,
          f"rc={result.rc} err={result.err!r} cert={S.cert_records(cert_log)}")

    # Symlinked cert9.db leaf in .pki/nssdb is rejected.
    tag = "t19-symlink-leaf"
    home = S.new_home(tag)
    S.prep_state(home, S.fixture_a)
    S.place_ca(home, "canonical")
    pki = home / ".pki" / "nssdb"
    pki.mkdir(parents=True, mode=0o700)
    real_cert9 = home / "external-cert9.db"
    real_cert9.write_bytes(b"external cert9")
    (pki / "cert9.db").symlink_to(real_cert9)
    (pki / "key4.db").write_bytes(b"fake key4")
    wrapper = S.wrapper_copy("setup", tag=tag, fixture_store=S.fixture_a, certutil=True)
    env, log_dir, cert_log, cert_state, tmp = setup_case_env(S, tag, home)
    result = S.run_wrapper(wrapper, env=env, cwd=home, timeout=20)
    check("T19 symlinked cert9.db leaf is rejected before certutil",
          result.rc == 1 and not result.timed_out
          and f"[-] Refusing symlinked NSS cert9.db in: {pki}" in result.err
          and S.cert_records(cert_log) == []
          and real_cert9.read_bytes() == b"external cert9",
          f"rc={result.rc} err={result.err!r}")

    # Symlinked key4.db in a profile store is rejected before writer selection.
    tag = "t19-symlink-key4"
    home = S.new_home(tag)
    S.prep_state(home, S.fixture_a)
    S.place_ca(home, "canonical")
    store = home / ".mozilla" / "firefox" / "profiles" / "p"
    store.mkdir(parents=True, mode=0o700)
    (store / "cert9.db").write_bytes(b"fake cert9")
    real_key4 = home / "external-key4.db"
    real_key4.write_bytes(b"external key4")
    (store / "key4.db").symlink_to(real_key4)
    wrapper = S.wrapper_copy("setup", tag=tag, fixture_store=S.fixture_a, certutil=True)
    env, log_dir, cert_log, cert_state, tmp = setup_case_env(S, tag, home)
    result = S.run_wrapper(wrapper, env=env, cwd=home, timeout=20)
    check("T19 symlinked key4.db is rejected before writer selection",
          result.rc == 1 and not result.timed_out
          and f"[-] Refusing symlinked NSS key4.db in: {store}" in result.err
          and S.cert_records(cert_log) == []
          and real_key4.read_bytes() == b"external key4",
          f"rc={result.rc} err={result.err!r} cert={S.cert_records(cert_log)}")


def test_t20(S):
    tag = "t20-aggregation"
    home = S.new_home(tag)
    S.prep_state(home, S.fixture_a)
    S.place_ca(home, "canonical")
    fail_store = S.make_fake_store(home / ".config" / "mozilla" / "firefox" / "profiles" / "fail")
    ok_store = S.make_fake_store(home / ".mozilla" / "firefox" / "profiles" / "ok")
    fail_before = snapshot_tree(fail_store)
    wrapper = S.wrapper_copy("setup", tag=tag, fixture_store=S.fixture_a, certutil=True)
    env, _, cert_log, _, _ = setup_case_env(
        S, tag, home,
        extra_env={"CERTUTIL_FAIL_DB_SUBSTR": "fail", "CERTUTIL_FAIL_OP": "L"},
    )
    result = S.run_wrapper(wrapper, env=env, cwd=home, timeout=20)
    a_recs = [r for r in S.cert_records(cert_log) if r["op"] == "A"]
    combined = result.out + result.err
    check("T20 separate-root failure and success aggregate to rc1 with both outcomes visible",
          result.rc == 1 and not result.timed_out
          and f"[-] Cannot read NSS database: {fail_store}" in combined
          and f"[+] installed and verified in: {ok_store}" in combined
          and snapshot_tree(fail_store) == fail_before
          and len(a_recs) == 1
          and a_recs[0]["db"] == str(ok_store)
          and a_recs[0]["import_hash"] == S.cas["canonical"][1],
          f"rc={result.rc} err={result.err!r} A={a_recs}")


def test_t25(S):
    secret = "T25-SENTINEL-PASSWORD-NOT-LOGGED"

    def make_protected_case(tag, extra_env=None):
        home = S.new_home(tag)
        S.prep_state(home, S.fixture_a)
        S.place_ca(home, "canonical")
        store = S.make_fake_store(home / ".pki" / "nssdb")
        store_before = snapshot_tree(store)
        wrapper = S.wrapper_copy("setup", tag=tag, fixture_store=S.fixture_a, certutil=True)
        log_dir = S.new_logdir(tag)
        cert_log = S.new_logdir(tag + "-cert")
        cert_state = S.work / f"cert-state-{tag}"
        cert_state.mkdir(parents=True, exist_ok=True)
        tmp = S.new_tmp(tag)
        base_extra = {
            "CERTUTIL_REQUIRE_PASSWORD": "1",
            "CERTUTIL_EXPECTED_PASSWORD": secret,
        }
        if extra_env:
            base_extra.update(extra_env)
        env = S.env(
            home, tmpdir=tmp, java_log=log_dir, cert_state=cert_state,
            cert_log=cert_log, extra=base_extra,
        )
        return home, wrapper, env, log_dir, cert_log, tmp, store, store_before

    # Non-TTY stdin /dev/null.
    tag = "t25-notty"
    home, wrapper, env, log_dir, cert_log, tmp, store, store_before = make_protected_case(tag)
    result = S.run_wrapper(wrapper, env=env, cwd=home, timeout=20)
    check("T25 non-TTY protected store fails explicitly without mutation",
          result.rc == 1 and not result.timed_out
          and f"NSS database requires a password and stdin is not a terminal: {store}" in result.err
          and not [r for r in S.cert_records(cert_log) if r["op"] == "A"]
          and snapshot_tree(store) == store_before
          and list(tmp.iterdir()) == [],
          f"rc={result.rc} err={result.err!r} A={S.cert_records(cert_log)}")

    # Closed stdin fd 0.
    tag = "t25-closed-stdin"
    home, wrapper, env, log_dir, cert_log, tmp, store, store_before = make_protected_case(tag)
    result = S.run_wrapper(wrapper, env=env, cwd=home, timeout=20, close_stdin=True)
    check("T25 closed stdin protected store fails explicitly without mutation",
          result.rc == 1 and not result.timed_out
          and f"NSS database requires a password and stdin is not a terminal: {store}" in result.err
          and not [r for r in S.cert_records(cert_log) if r["op"] == "A"]
          and snapshot_tree(store) == store_before
          and list(tmp.iterdir()) == [],
          f"rc={result.rc} err={result.err!r} A={S.cert_records(cert_log)}")

    def pty_responder_once(payload_bytes):
        state = {"sent": False}

        def responder(stderr_bytes, _stdout_bytes, _tty_bytes):
            if not state["sent"] and b"[i] NSS database password for " in stderr_bytes:
                state["sent"] = True
                return payload_bytes
            return None

        return responder, state

    # EOF at terminal prompt via PTY (Ctrl-D, no hangup).
    tag = "t25-eof"
    home, wrapper, env, log_dir, cert_log, tmp, store, store_before = make_protected_case(tag)
    responder, state = pty_responder_once(b"\x04")
    result = S.pty.run_pty([S.bash, str(wrapper)], env, cwd=str(home),
                           responder=responder, timeout=20)
    check("T25 terminal EOF fails bounded without mutation and restores termios",
          result.rc == 1 and not result.timed_out
          and state["sent"]
          and b"[i] NSS database password for " in result.stderr
          and b"NSS password entry canceled or empty" in result.stderr
          and not [r for r in S.cert_records(cert_log) if r["op"] == "A"]
          and snapshot_tree(store) == store_before
          and list(tmp.iterdir()) == []
          and result.echo_disabled_seen and result.echo_restored,
          f"rc={result.rc} timed_out={result.timed_out} err={result.stderr!r}")

    # Ctrl-C cancellation at terminal prompt.
    tag = "t25-cancel"
    home, wrapper, env, log_dir, cert_log, tmp, store, store_before = make_protected_case(tag)
    responder, state = pty_responder_once(b"\x03")
    result = S.pty.run_pty([S.bash, str(wrapper)], env, cwd=str(home),
                           responder=responder, timeout=20)
    check("T25 terminal cancel exits 130 separately without mutation",
          result.rc == 130 and not result.timed_out
          and state["sent"]
          and b"AutoFirma setup canceled" in result.stderr
          and not [r for r in S.cert_records(cert_log) if r["op"] == "A"]
          and snapshot_tree(store) == store_before
          and list(tmp.iterdir()) == []
          and result.echo_restored,
          f"rc={result.rc} timed_out={result.timed_out} err={result.stderr!r}")

    # Empty password at terminal prompt fails explicitly without mutation.
    tag = "t25-empty"
    home, wrapper, env, log_dir, cert_log, tmp, store, store_before = make_protected_case(tag)
    responder, state = pty_responder_once(b"\n")
    result = S.pty.run_pty([S.bash, str(wrapper)], env, cwd=str(home),
                           responder=responder, timeout=20)
    check("T25 terminal empty password fails explicitly without mutation",
          result.rc == 1 and not result.timed_out
          and state["sent"]
          and b"NSS password entry canceled or empty" in result.stderr
          and not [r for r in S.cert_records(cert_log) if r["op"] == "A"]
          and snapshot_tree(store) == store_before
          and list(tmp.iterdir()) == [],
          f"rc={result.rc} err={result.stderr!r}")


def setup_theme_case(S, tag, extra_env=None):
    home = S.new_home(tag)
    S.prep_state(home, S.fixture_a)
    S.place_ca(home, "canonical")
    S.make_fake_store(home / ".pki" / "nssdb")
    wrapper = S.wrapper_copy("setup", tag=tag, fixture_store=S.fixture_a, certutil=True)
    env, log_dir, cert_log, _, _ = setup_case_env(
        S, tag, home, extra_env=extra_env
    )
    result = S.run_wrapper(wrapper, env=env, cwd=home, timeout=20)
    return result, log_dir, cert_log, home


def test_t26_gtk_theme(S):
    home = S.new_home("t26-app-unset")
    wrapper = S.wrapper_copy("app", tag="t26-app-unset")
    result, log_dir, _, _ = common_app_run(S, "t26-app-unset", home, wrapper)
    rec = S.java_record(log_dir, "app")
    check("T26 app gets forced GTK_THEME=Adwaita when caller leaves it unset",
          result.rc == 0 and not result.timed_out and rec is not None
          and rec["gtk_theme_set"] is True and rec["gtk_theme"] == "Adwaita"
          and rec["argv"] == APP_OPTS + ["-jar", str(S.app_dir(home) / "autofirma.jar")],
          f"rc={result.rc} err={result.err!r} rec={rec}")

    home = S.new_home("t26-app-dark")
    wrapper = S.wrapper_copy("app", tag="t26-app-dark")
    result, log_dir, _, _ = common_app_run(
        S, "t26-app-dark", home, wrapper,
        extra_env={"GTK_THEME": "Adwaita:dark"},
    )
    rec = S.java_record(log_dir, "app")
    check("T26 app overrides caller GTK_THEME=Adwaita:dark with Adwaita",
          result.rc == 0 and not result.timed_out and rec is not None
          and rec["gtk_theme_set"] is True and rec["gtk_theme"] == "Adwaita"
          and rec["argv"] == APP_OPTS + ["-jar", str(S.app_dir(home) / "autofirma.jar")],
          f"rc={result.rc} err={result.err!r} rec={rec}")

    result, log_dir, cert_log, home = setup_theme_case(S, "t26-setup-unset")
    rec = S.java_record(log_dir, "configurator")
    cert_themes = S.cert_gtk_theme(cert_log)
    check("T26 setup configurator gets forced GTK_THEME=Adwaita when caller leaves it unset",
          result.rc == 0 and not result.timed_out and rec is not None
          and rec["gtk_theme_set"] is True and rec["gtk_theme"] == "Adwaita"
          and rec["argv"] == ["-jar", str(S.app_dir(home) / "autofirmaConfigurador.jar")],
          f"rc={result.rc} err={result.err!r} rec={rec}")
    check("T26 setup certutil does not inherit wrapper GTK_THEME when caller leaves it unset",
          cert_themes and all(theme is None for theme in cert_themes),
          f"rc={result.rc} err={result.err!r} cert_themes={cert_themes}")

    result, log_dir, cert_log, home = setup_theme_case(
        S, "t26-setup-dark", extra_env={"GTK_THEME": "Adwaita:dark"}
    )
    rec = S.java_record(log_dir, "configurator")
    cert_themes = S.cert_gtk_theme(cert_log)
    check("T26 setup configurator overrides caller dark GTK_THEME with Adwaita",
          result.rc == 0 and not result.timed_out and rec is not None
          and rec["gtk_theme_set"] is True and rec["gtk_theme"] == "Adwaita"
          and rec["argv"] == ["-jar", str(S.app_dir(home) / "autofirmaConfigurador.jar")],
          f"rc={result.rc} err={result.err!r} rec={rec}")
    check("T26 setup certutil sees caller GTK_THEME unchanged, not forced Adwaita",
          cert_themes and all(theme == "Adwaita:dark" for theme in cert_themes),
          f"rc={result.rc} err={result.err!r} cert_themes={cert_themes}")


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--work", required=True)
    parser.add_argument("--fixtures", required=True)
    parser.add_argument("--bash", required=True)
    parser.add_argument("--coreutils", required=True)
    parser.add_argument("--diffutils", required=True)
    parser.add_argument("--findutils", required=True)
    parser.add_argument("--util-linux", required=True)
    parser.add_argument("--wrapper-app", required=True)
    parser.add_argument("--wrapper-setup", required=True)
    parser.add_argument("--jars", required=True)
    parser.add_argument("--version", required=True)
    parser.add_argument("--openssl", required=True)
    parser.add_argument("--old-certutil", required=True)
    parser.add_argument("--new-certutil", required=True)
    parser.add_argument("--fixture-store-a", required=True)
    parser.add_argument("--fixture-store-b", required=True)
    parser.add_argument("--pty-helper", required=True)
    args = parser.parse_args()

    S = Suite(args)
    tests = [
        ("T08", test_t08),
        ("T09", test_t09),
        ("T10", test_t10),
        ("T11", test_t11),
        ("T12", test_t12),
        ("T13", test_t13),
        ("T14", test_t14),
        ("T17", test_t17),
        ("T18", test_t18),
        ("T19", test_t19),
        ("T20", test_t20),
        ("T24", test_t24_wrapper_env),
        ("T25", test_t25),
        ("T26", test_t26_gtk_theme),
    ]
    for name, fn in tests:
        print(f"\n=== {name} ===", flush=True)
        try:
            fn(S)
        except Exception as exc:
            import traceback
            traceback.print_exc()
            check(f"{name} completed without test harness exception", False, repr(exc))
    sys.exit(S.print_summary())


if __name__ == "__main__":
    main()
