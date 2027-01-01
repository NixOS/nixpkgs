#!/usr/bin/env python3
"""Focused real NSS/OpenSSL trust tests for AutoFirma setup wrapper.

The wrapper runs with real certutil (old nss.tools and nss_latest.tools) and
real OpenSSL. A labelled certutil-observe wrapper records only metadata
(identity, argv and password-file mode, never contents) and execs the real
certutil. No real user profile, key, certificate or document is used.
"""

import argparse
import hashlib
import importlib.util
import os
import re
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


def sha256_file(path):
    h = hashlib.sha256()
    with open(path, "rb") as fh:
        for chunk in iter(lambda: fh.read(65536), b""):
            h.update(chunk)
    return h.hexdigest()


def sha256_bytes(data):
    return hashlib.sha256(data).hexdigest()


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
        self.wrapper_src = Path(args.wrapper_setup)
        self.jars = args.jars
        self.version = args.version
        self.openssl = args.openssl
        self.old_certutil = args.old_certutil
        self.new_certutil = args.new_certutil
        self.pty = load_module(Path(args.pty_helper), "pty_run")
        self.home_seq = 0
        self.wrapper_seq = 0
        self.homes = self.work / "homes"
        self.homes.mkdir(parents=True, exist_ok=True)
        self.logs = self.work / "logs"
        self.logs.mkdir(parents=True, exist_ok=True)
        self.tmp_root = self.work / "tmp"
        self.tmp_root.mkdir(parents=True, exist_ok=True)
        self.passfiles = self.work / "passfiles"
        self.passfiles.mkdir(parents=True, mode=0o700)
        self.passfiles.chmod(0o700)
        self.shims = self.work / "shims"
        self.shims.mkdir(parents=True, exist_ok=True)
        self.wrappers = self.work / "wrappers"
        self.wrappers.mkdir(parents=True, exist_ok=True)
        self.pass_seq = 0
        self._install_shims()
        self._make_cas()

    def _install_shims(self):
        java_template = (self.fixtures / "java-shim.sh").read_text()
        java = self.shims / "java"
        java.write_text(java_template.replace("#!@BASH@", f"#!{self.bash}"))
        java.chmod(0o755)
        obs_template = (self.fixtures / "certutil-observe.sh").read_text()
        self.observe_old = self.shims / "certutil-observe-old"
        self.observe_new = self.shims / "certutil-observe-new"
        for path, real, ident in (
            (self.observe_old, self.old_certutil, "old"),
            (self.observe_new, self.new_certutil, "new"),
        ):
            text = obs_template.replace("#!@BASH@", f"#!{self.bash}")
            text = text.replace("@REAL@", real).replace("@ID@", ident)
            path.write_text(text)
            path.chmod(0o755)

    def _make_cas(self):
        self.cas = {}
        ca_dir = self.work / "cas"
        ca_dir.mkdir(parents=True, exist_ok=True)
        for name in ("canonical", "lower", "mixed", "oldca", "unrelated"):
            pem = ca_dir / f"{name}.pem"
            key = ca_dir / f"{name}.key"
            der = ca_dir / f"{name}.der"
            subprocess.run(
                [
                    self.openssl, "req", "-x509", "-newkey", "rsa:2048",
                    "-nodes", "-sha256", "-keyout", str(key), "-out", str(pem),
                    "-days", "2", "-subj", f"/CN=AutoFirma Trust {name}",
                ],
                check=True, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL,
            )
            subprocess.run(
                [self.openssl, "x509", "-in", str(pem), "-outform", "DER", "-out", str(der)],
                check=True, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL,
            )
            self.cas[name] = (der, sha256_file(der))

    def new_home(self, tag):
        self.home_seq += 1
        home = self.homes / f"{self.home_seq:03d}-{tag}"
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

    def base_path(self):
        return os.pathsep.join([
            str(self.shims),
            self.coreutils,
            self.diffutils,
            self.findutils,
            self.util_linux,
        ])

    def env(self, home, tmpdir, java_log=None, observe_log=None, extra=None):
        env = {
            "HOME": str(home),
            "TMPDIR": str(tmpdir),
            "XDG_CONFIG_HOME": str(Path(home) / ".config"),
            "XDG_DATA_HOME": str(Path(home) / ".local" / "share"),
            "XDG_CACHE_HOME": str(Path(home) / ".cache"),
            "XDG_STATE_HOME": str(Path(home) / ".local" / "state"),
            "PATH": self.base_path(),
            "LANG": "C",
            "LC_ALL": "C",
        }
        if java_log is not None:
            env["JAVA_SHIM_LOG_DIR"] = str(java_log)
        if observe_log is not None:
            env["CERTUTIL_OBSERVE_LOG_DIR"] = str(observe_log)
        if extra:
            for k, v in extra.items():
                if v is None:
                    env.pop(k, None)
                else:
                    env[k] = str(v)
        return env

    def tool_env(self, home, tmpdir):
        return {
            "HOME": str(home),
            "TMPDIR": str(tmpdir),
            "PATH": self.base_path(),
            "LANG": "C",
            "LC_ALL": "C",
        }

    def wrapper_copy(self, tag):
        self.wrapper_seq += 1
        tag = f"{tag}-{self.wrapper_seq}"
        text = self.wrapper_src.read_text()
        old_count = text.count(self.old_certutil)
        new_count = text.count(self.new_certutil)
        if old_count != 1 or new_count != 1:
            raise AssertionError(
                f"certutil path counts old={old_count} new={new_count} != 1"
            )
        text = text.replace(self.old_certutil, str(self.observe_old))
        text = text.replace(self.new_certutil, str(self.observe_new))
        if self.old_certutil in text or self.new_certutil in text:
            raise AssertionError("real certutil path remained after observe substitution")
        if text.count(str(self.observe_old)) != 1 or text.count(str(self.observe_new)) != 1:
            raise AssertionError("observe substitution verification failed")
        dest = self.wrappers / f"{tag}.sh"
        dest.write_text(text)
        dest.chmod(0o755)
        return dest

    def marker_bytes(self):
        manifest = Path(self.jars) / "lib" / "Autofirma" / "payload.sha256"
        manifest_hash = sha256_file(manifest)
        return f"{self.version}\n{manifest_hash}\n".encode()

    def prep_state(self, home):
        home = Path(home)
        home.mkdir(parents=True, exist_ok=True, mode=0o700)
        home.chmod(0o700)
        app = home / ".local" / "share" / "autofirma"
        app.mkdir(parents=True, mode=0o700, exist_ok=True)
        app.chmod(0o700)
        store_dir = Path(self.jars) / "lib" / "Autofirma"
        for name in ("autofirma.jar", "autofirmaConfigurador.jar", "Autofirma.png"):
            shutil.copyfile(store_dir / name, app / name)
            (app / name).chmod(0o600)
        marker = app / ".nix-version"
        marker.write_bytes(self.marker_bytes())
        marker.chmod(0o600)
        return app

    def app_dir(self, home):
        return Path(home) / ".local" / "share" / "autofirma"

    def place_ca(self, home, ca_name, filename="Autofirma_ROOT.cer"):
        app = self.app_dir(home)
        app.mkdir(parents=True, mode=0o700, exist_ok=True)
        app.chmod(0o700)
        dest = app / filename
        if dest.exists() or dest.is_symlink():
            dest.unlink()
        shutil.copyfile(self.cas[ca_name][0], dest)
        dest.chmod(0o600)
        return dest

    def make_passfile(self, password):
        self.pass_seq += 1
        p = self.passfiles / f"pass-{self.pass_seq:03d}"
        p.write_text(password + "\n")
        p.chmod(0o600)
        return p

    def tool_run(self, args, home, tmpdir, timeout=30):
        return subprocess.run(
            args,
            stdin=subprocess.DEVNULL,
            stdout=subprocess.PIPE,
            stderr=subprocess.PIPE,
            env=self.tool_env(home, tmpdir),
            timeout=timeout,
        )

    def init_sql(self, db_dir, certutil, home, tmpdir, password=None):
        Path(db_dir).mkdir(parents=True, mode=0o700, exist_ok=True)
        if password is None:
            args = [certutil, "-N", "-d", f"sql:{db_dir}", "--empty-password"]
            passfile = "/dev/null"
        else:
            pf = self.make_passfile(password)
            args = [certutil, "-N", "-d", f"sql:{db_dir}", "-f", str(pf)]
            passfile = str(pf)
        r = self.tool_run(args, home, tmpdir)
        if r.returncode != 0:
            raise RuntimeError(f"certutil -N failed rc={r.returncode} err={r.stderr!r}")
        return passfile

    def init_dbm(self, db_dir, certutil, home, tmpdir):
        Path(db_dir).mkdir(parents=True, mode=0o700, exist_ok=True)
        r = self.tool_run(
            [certutil, "-N", "-d", f"dbm:{db_dir}", "--empty-password"], home, tmpdir
        )
        return r

    def add_cert(self, db_dir, certutil, nick, der_path, home, tmpdir,
                 trust="C,,", passfile="/dev/null"):
        r = self.tool_run(
            [certutil, "-A", "-d", f"sql:{db_dir}", "-n", nick,
             "-i", str(der_path), "-t", trust, "-f", str(passfile)],
            home, tmpdir,
        )
        if r.returncode != 0:
            raise RuntimeError(f"certutil -A failed rc={r.returncode} err={r.stderr!r}")

    def list_certs(self, db_dir, certutil, home, tmpdir, passfile="/dev/null"):
        r = self.tool_run(
            [certutil, "-L", "-d", f"sql:{db_dir}", "-f", str(passfile)],
            home, tmpdir,
        )
        if r.returncode != 0:
            return None
        entries = {}
        out = r.stdout.decode("utf-8", "replace")
        for line in out.splitlines():
            line = line.rstrip()
            if not line:
                continue
            if line.startswith("Certificate Nickname") and "Trust Attributes" in line:
                continue
            if "SSL,S/MIME,JAR/XPI" in line:
                continue
            parts = line.rsplit(None, 1)
            if len(parts) == 2:
                entries[parts[0].rstrip()] = parts[1]
        return entries

    def export_fp(self, db_dir, certutil, nick, home, tmpdir, passfile="/dev/null"):
        r = self.tool_run(
            [certutil, "-L", "-d", f"sql:{db_dir}", "-f", str(passfile),
             "-n", nick, "-r"],
            home, tmpdir,
        )
        if r.returncode != 0 or not r.stdout:
            return None
        return sha256_bytes(r.stdout)

    def observe_records(self, log_dir):
        path = Path(log_dir) / "observe.records"
        if not path.exists():
            return []
        tokens = parse_nul_tokens(path.read_bytes())
        records = []
        i = 0
        while i < len(tokens):
            if tokens[i] != b"I":
                raise AssertionError(f"malformed observe record marker at {i}")
            i += 1
            ident = tokens[i].decode(); i += 1
            op = tokens[i].decode(); i += 1
            argc = int(tokens[i].decode()); i += 1
            passfile = tokens[i].decode("utf-8", "surrogateescape"); i += 1
            args = [tokens[i + j].decode("utf-8", "surrogateescape") for j in range(argc)]
            i += argc
            if tokens[i] != b"M":
                raise AssertionError("missing observe mode marker")
            i += 1
            mode = tokens[i].decode(); i += 1
            records.append({
                "id": ident,
                "op": op,
                "args": args,
                "passfile": passfile,
                "mode": mode,
            })
        return records

    def observe_failures(self, log_dir):
        path = Path(log_dir) / "observe.failures"
        if not path.exists():
            return []
        tokens = parse_nul_tokens(path.read_bytes())
        return [tuple(t.decode("utf-8", "surrogateescape") for t in tokens[i:i + 3])
                for i in range(0, len(tokens), 3)]

    def observe_simulated(self, log_dir):
        path = Path(log_dir) / "observe.simulated"
        if not path.exists():
            return []
        tokens = parse_nul_tokens(path.read_bytes())
        return [tuple(t.decode("utf-8", "surrogateescape") for t in tokens[i:i + 4])
                for i in range(0, len(tokens), 4)]

    def run_setup_case(self, tag, home, extra=None, timeout=25, wrapper=None):
        wrapper = wrapper or self.wrapper_copy(tag)
        java_log = self.new_logdir(tag + "-java")
        observe_log = self.new_logdir(tag + "-observe")
        tmp = self.new_tmp(tag)
        env = self.env(home, tmp, java_log=java_log, observe_log=observe_log, extra=extra)
        result = self.run_wrapper(wrapper, env, home, timeout=timeout)
        return SimpleNamespace(
            wrapper=wrapper, java_log=java_log, observe_log=observe_log,
            tmp=tmp, env=env, result=result,
        )

    def run_wrapper(self, wrapper, env, cwd, timeout=25):
        proc = subprocess.Popen(
            [self.bash, str(wrapper)],
            env=env,
            cwd=str(cwd),
            stdin=subprocess.DEVNULL,
            stdout=subprocess.PIPE,
            stderr=subprocess.PIPE,
            preexec_fn=os.setsid,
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
            rc=rc, stdout=out, stderr=err,
            out=out.decode("utf-8", "replace"),
            err=err.decode("utf-8", "replace"),
            timed_out=timed_out,
        )

    def print_summary(self):
        failed = [r for r in RESULTS if not r[1]]
        print(f"\nTOTAL={len(RESULTS)} PASS={len(RESULTS)-len(failed)} FAIL={len(failed)}")
        for name, _, detail in failed:
            print(f"FAILED: {name}")
            if detail:
                print("  " + str(detail).replace("\n", "\n  ")[:2000])
        return 1 if failed else 0


def socket_state(S, store, certutil, home, tmp, passfile="/dev/null"):
    entries = S.list_certs(store, certutil, home, tmp, passfile=passfile)
    fp = S.export_fp(store, certutil, "SocketAutoFirma", home, tmp, passfile=passfile)
    return entries, fp


def init_store_with_cert(S, store, creator, importer, nick, ca_name, trust,
                         home, tmp):
    init_tool = S.old_certutil if creator == "old" else S.new_certutil
    add_tool = S.old_certutil if importer == "old" else S.new_certutil
    S.init_sql(store, init_tool, home, tmp)
    S.add_cert(store, add_tool, nick, S.cas[ca_name][0], home, tmp, trust=trust)


def inspect_export_records(recs, store):
    db_arg = f"sql:{store}"
    out = []
    for r in recs:
        args = r["args"]
        if r["op"] != "-L" or db_arg not in args or "-r" not in args:
            continue
        if "-n" not in args:
            continue
        idx = args.index("-n")
        if idx + 1 < len(args) and args[idx + 1] == "SocketAutoFirma":
            out.append(r)
    return out


def inspect_exports(recs, store):
    return [r["id"] for r in inspect_export_records(recs, store)]


def mutation_records(recs):
    return [r for r in recs if r["op"] in ("-A", "-D", "-M")]


def removal_command_line(S, store, certutil=None):
    if certutil is None:
        certutil = S.observe_new
    script = "printf '%q -D -d %q -n %q' \"$1\" \"sql:$2\" \"$3\""
    r = subprocess.run(
        [S.bash, "-c", script, "bash", str(certutil), str(store),
         "SocketAutoFirma"],
        stdout=subprocess.PIPE, stderr=subprocess.PIPE, check=True,
    )
    return r.stdout.decode("utf-8", "surrogateescape")


def rotation_help_lines(S, store):
    return [
        "If you regenerated the AutoFirma CA, verify the existing certificate before removing it.",
        "Close applications using this database, then remove the obsolete entry with:",
        removal_command_line(S, store),
        "Run autofirma-setup again.",
    ]


def test_t21(S):
    tag = "t21"
    home = S.new_home(tag)
    S.prep_state(home)
    S.place_ca(home, "canonical")
    t = S.new_tmp(tag + "-setup")
    old_store = home / ".config" / "mozilla" / "firefox" / "profiles" / "old"
    new_store = home / ".mozilla" / "firefox" / "profiles" / "new"
    pki_store = home / ".pki" / "nssdb"
    non_target = home / ".mozilla" / "firefox" / "profiles" / "non-target"
    non_target.mkdir(parents=True, mode=0o700)
    (non_target / "prefs.js").write_text("// non-target fixture\n")
    (non_target / "extra.bin").write_bytes(b"unchanged non-target bytes\n")
    non_target_before = snapshot_tree(non_target)

    S.init_sql(old_store, S.old_certutil, home, t)
    S.add_cert(old_store, S.old_certutil, "UnrelatedCA", S.cas["unrelated"][0], home, t)
    pkcs11_old = old_store / "pkcs11.txt"
    pkcs11_old.write_text("old-store pkcs11 fixture\n")
    pkcs11_old_before = sha256_file(pkcs11_old)

    S.init_sql(new_store, S.new_certutil, home, t)
    S.add_cert(new_store, S.new_certutil, "UnrelatedCA", S.cas["unrelated"][0], home, t)
    pkcs11_new = new_store / "pkcs11.txt"
    pkcs11_new.write_text("new-store pkcs11 fixture\n")
    pkcs11_new_before = sha256_file(pkcs11_new)

    S.init_sql(pki_store, S.old_certutil, home, t)
    S.add_cert(pki_store, S.old_certutil, "UnrelatedCA", S.cas["unrelated"][0], home, t)

    case = S.run_setup_case(tag, home, timeout=40)
    result = case.result
    recs = S.observe_records(case.observe_log)
    canonical_fp = S.cas["canonical"][1]
    unrelated_fp = S.cas["unrelated"][1]

    old_entries, old_fp = socket_state(S, old_store, S.new_certutil, home, t)
    new_entries, new_fp = socket_state(S, new_store, S.new_certutil, home, t)
    pki_entries, pki_fp = socket_state(S, pki_store, S.new_certutil, home, t)
    old_old_entries, old_old_fp = socket_state(S, old_store, S.old_certutil, home, t)

    check("T21 real old/new SQL and .pki stores import canonical CA with exact DER and C,,",
          result.rc == 0 and not result.timed_out
          and old_entries is not None and old_entries.get("SocketAutoFirma") == "C,,"
          and new_entries is not None and new_entries.get("SocketAutoFirma") == "C,,"
          and pki_entries is not None and pki_entries.get("SocketAutoFirma") == "C,,"
          and old_fp == canonical_fp and new_fp == canonical_fp and pki_fp == canonical_fp
          and old_old_entries is not None and old_old_entries.get("SocketAutoFirma") == "C,,"
          and old_old_fp == canonical_fp,
          f"rc={result.rc} err={result.err!r} old={old_entries}/{old_fp} new={new_entries}/{new_fp} pki={pki_entries}/{pki_fp}")
    check("T21 unrelated CA preserved in all stores",
          old_entries is not None and old_entries.get("UnrelatedCA") == "C,,"
          and new_entries is not None and new_entries.get("UnrelatedCA") == "C,,"
          and pki_entries is not None and pki_entries.get("UnrelatedCA") == "C,,"
          and S.export_fp(old_store, S.new_certutil, "UnrelatedCA", home, t) == unrelated_fp
          and S.export_fp(new_store, S.new_certutil, "UnrelatedCA", home, t) == unrelated_fp
          and S.export_fp(pki_store, S.new_certutil, "UnrelatedCA", home, t) == unrelated_fp,
          f"old={old_entries} new={new_entries} pki={pki_entries}")
    check("T21 non-target profile and pkcs11.txt bytes unchanged",
          snapshot_tree(non_target) == non_target_before
          and sha256_file(pkcs11_old) == pkcs11_old_before
          and sha256_file(pkcs11_new) == pkcs11_new_before,
          "target pkcs11/non-target changed")
    check("T21 observe records old/new identities and password-file modes without contents",
          any(r["id"] == "old" and r["op"] == "-A" for r in recs)
          and any(r["id"] == "new" and r["op"] in ("-L", "-K") for r in recs)
          and all(r["mode"] == "600" for r in recs if r["passfile"] not in ("/dev/null", "")),
          f"recs={[(r['id'], r['op'], r['mode']) for r in recs]}")

    # Idempotent second run: already trusted, no -A records.
    case2 = S.run_setup_case(tag + "-idempotent", home, timeout=40)
    combined2 = case2.result.out + case2.result.err
    recs2 = S.observe_records(case2.observe_log)
    old_entries2, old_fp2 = socket_state(S, old_store, S.new_certutil, home, t)
    new_entries2, new_fp2 = socket_state(S, new_store, S.new_certutil, home, t)
    pki_entries2, pki_fp2 = socket_state(S, pki_store, S.new_certutil, home, t)
    check("T21 idempotent already-trusted run exits 0 with no -A and unchanged trust",
          case2.result.rc == 0 and not case2.result.timed_out
          and combined2.count("[+] already trusted in:") == 3
          and not [r for r in recs2 if r["op"] == "-A"]
          and old_entries2 == old_entries and old_fp2 == canonical_fp
          and new_entries2 == new_entries and new_fp2 == canonical_fp
          and pki_entries2 == pki_entries and pki_fp2 == canonical_fp
          and snapshot_tree(non_target) == non_target_before
          and sha256_file(pkcs11_old) == pkcs11_old_before
          and sha256_file(pkcs11_new) == pkcs11_new_before,
          f"rc={case2.result.rc} out={case2.result.out!r} err={case2.result.err!r} A={[r for r in recs2 if r['op']=='-A']}")

    # Conflict: SocketAutoFirma nickname holds a different DER.
    tag = "t21-conflict-nickname"
    home = S.new_home(tag)
    S.prep_state(home)
    S.place_ca(home, "canonical")
    t = S.new_tmp(tag)
    store = home / ".pki" / "nssdb"
    S.init_sql(store, S.old_certutil, home, t)
    S.add_cert(store, S.old_certutil, "SocketAutoFirma", S.cas["oldca"][0], home, t)
    before_store = snapshot_tree(store)
    case = S.run_setup_case(tag, home)
    recs = S.observe_records(case.observe_log)
    entries = S.list_certs(store, S.new_certutil, home, t)
    fp = S.export_fp(store, S.new_certutil, "SocketAutoFirma", home, t)
    check("T21 conflicted SocketAutoFirma nickname fails rc1 and leaves store intact",
          case.result.rc == 1 and not case.result.timed_out
          and f"SocketAutoFirma nickname holds a different certificate in: {store}" in case.result.err
          and not [r for r in recs if r["op"] == "-A"]
          and snapshot_tree(store) == before_store
          and entries is not None and entries.get("SocketAutoFirma") == "C,,"
          and fp == S.cas["oldca"][1],
          f"rc={case.result.rc} err={case.result.err!r} A={[r for r in recs if r['op']=='-A']}")

    # Conflict: same DER under another nickname.
    tag = "t21-conflict-other-nick"
    home = S.new_home(tag)
    S.prep_state(home)
    S.place_ca(home, "canonical")
    t = S.new_tmp(tag)
    store = home / ".pki" / "nssdb"
    S.init_sql(store, S.old_certutil, home, t)
    S.add_cert(store, S.old_certutil, "OtherRoot", S.cas["canonical"][0], home, t)
    before_store = snapshot_tree(store)
    case = S.run_setup_case(tag, home)
    recs = S.observe_records(case.observe_log)
    entries = S.list_certs(store, S.new_certutil, home, t)
    fp = S.export_fp(store, S.new_certutil, "OtherRoot", home, t)
    check("T21 same DER under another nickname fails rc1 and leaves store intact",
          case.result.rc == 1 and not case.result.timed_out
          and f"Certificate already present under another nickname in: {store}" in case.result.err
          and not [r for r in recs if r["op"] == "-A"]
          and snapshot_tree(store) == before_store
          and entries is not None and "SocketAutoFirma" not in entries
          and entries.get("OtherRoot") == "C,,"
          and fp == S.cas["canonical"][1],
          f"rc={case.result.rc} err={case.result.err!r} A={[r for r in recs if r['op']=='-A']}")


def test_t21_compat(S):
    canonical_fp = S.cas["canonical"][1]
    for creator in ("old", "new"):
        for importer in ("old", "new"):
            tag = f"t21-compat-{creator}-{importer}"
            home = S.new_home(tag)
            S.prep_state(home)
            S.place_ca(home, "canonical")
            t = S.new_tmp(tag)
            store = home / ".pki" / "nssdb"
            init_store_with_cert(S, store, creator, importer, "SocketAutoFirma",
                                 "canonical", "C,,", home, t)
            before = snapshot_tree(store)
            old_entries0, old_fp0 = socket_state(S, store, S.old_certutil, home, t)
            new_entries0, new_fp0 = socket_state(S, store, S.new_certutil, home, t)
            old_trust_seen = old_entries0.get("SocketAutoFirma") if old_entries0 is not None else None
            expected_exports = ["old"] if old_trust_seen == "C,," else ["old", "new"]
            case = S.run_setup_case(tag, home)
            recs = S.observe_records(case.observe_log)
            combined = case.result.out + case.result.err
            old_entries, old_fp = socket_state(S, store, S.old_certutil, home, t)
            new_entries, new_fp = socket_state(S, store, S.new_certutil, home, t)
            exports = inspect_exports(recs, store)
            check(
                f"T21 compat ({creator} store, {importer} import C,,) already trusted rc0, zero mutations, readers/fallback verified",
                case.result.rc == 0 and not case.result.timed_out
                and combined.count("[+] already trusted in:") == 1
                and not mutation_records(recs)
                and snapshot_tree(store) == before
                and old_entries0 is not None
                and old_trust_seen in ("C,,", ",,")
                and new_entries0 is not None
                and new_entries0.get("SocketAutoFirma") == "C,,"
                and old_fp0 == canonical_fp and new_fp0 == canonical_fp
                and old_entries == old_entries0 and old_fp == old_fp0
                and new_entries == new_entries0 and new_fp == new_fp0
                and exports == expected_exports
                and list(case.tmp.iterdir()) == [],
                f"rc={case.result.rc} err={case.result.err!r} exports={exports} "
                f"old0={old_entries0}/{old_fp0} new0={new_entries0}/{new_fp0} "
                f"old={old_entries}/{old_fp} new={new_entries}/{new_fp}",
            )

    # The simulation hook keeps the legacy fallback covered even when the
    # pinned NSS versions can read trust written by each other.
    tag = "t21-compat-hidden-trust"
    home = S.new_home(tag)
    S.prep_state(home)
    S.place_ca(home, "canonical")
    t = S.new_tmp(tag)
    store = home / ".pki" / "nssdb"
    init_store_with_cert(S, store, "new", "new", "SocketAutoFirma",
                         "canonical", "C,,", home, t)
    before = snapshot_tree(store)
    case = S.run_setup_case(
        tag,
        home,
        extra={"CERTUTIL_OBSERVE_OLD_HIDE_TRUST_DB": str(store)},
    )
    recs = S.observe_records(case.observe_log)
    simulated = S.observe_simulated(case.observe_log)
    combined = case.result.out + case.result.err
    exports = inspect_exports(recs, store)
    check(
        "T21 compat simulated legacy hidden trust falls back to new, already trusted, zero mutations",
        case.result.rc == 0 and not case.result.timed_out
        and combined.count("[+] already trusted in:") == 1
        and not mutation_records(recs)
        and snapshot_tree(store) == before
        and exports == ["old", "new"]
        and ("hide-trust", "old", "-L", f"sql:{store}") in simulated
        and list(case.tmp.iterdir()) == [],
        f"rc={case.result.rc} err={case.result.err!r} exports={exports} "
        f"simulated={simulated}",
    )

    for creator in ("old", "new"):
        for importer in ("old", "new"):
            for trust in ("P,,", "p,,"):
                tag = f"t21-trust-{creator}-{importer}-{trust[0]}"
                home = S.new_home(tag)
                S.prep_state(home)
                S.place_ca(home, "canonical")
                t = S.new_tmp(tag)
                store = home / ".pki" / "nssdb"
                init_store_with_cert(S, store, creator, importer,
                                     "SocketAutoFirma", "canonical", trust,
                                     home, t)
                before = snapshot_tree(store)
                old_entries0, old_fp0 = socket_state(S, store, S.old_certutil, home, t)
                new_entries0, new_fp0 = socket_state(S, store, S.new_certutil, home, t)
                case = S.run_setup_case(tag, home)
                recs = S.observe_records(case.observe_log)
                old_entries, old_fp = socket_state(S, store, S.old_certutil, home, t)
                new_entries, new_fp = socket_state(S, store, S.new_certutil, home, t)
                check(
                    f"T21 trust mismatch ({creator} store, {importer} import {trust}) fails rc1 with zero mutations",
                    case.result.rc == 1 and not case.result.timed_out
                    and f"SocketAutoFirma has different trust attributes in: {store}" in case.result.err
                    and "If you regenerated the AutoFirma CA" not in case.result.err
                    and not mutation_records(recs)
                    and snapshot_tree(store) == before
                    and old_entries == old_entries0 and new_entries == new_entries0
                    and old_fp == canonical_fp and new_fp == canonical_fp
                    and list(case.tmp.iterdir()) == [],
                    f"rc={case.result.rc} err={case.result.err!r} "
                    f"old={old_entries} new={new_entries} before_old={old_entries0}",
                )

    for creator in ("old", "new"):
        for importer in ("old", "new"):
            tag = f"t21-der-{creator}-{importer}"
            home = S.new_home(tag)
            S.prep_state(home)
            S.place_ca(home, "canonical")
            t = S.new_tmp(tag)
            store = home / ".pki" / "nssdb"
            init_store_with_cert(S, store, creator, importer,
                                 "SocketAutoFirma", "oldca", "C,,", home, t)
            before = snapshot_tree(store)
            case = S.run_setup_case(tag, home)
            recs = S.observe_records(case.observe_log)
            entries = S.list_certs(store, S.new_certutil, home, t)
            fp = S.export_fp(store, S.new_certutil, "SocketAutoFirma", home, t)
            help_lines = [f"[i] {line}" for line in rotation_help_lines(S, store)]
            check(
                f"T21 structural different DER ({creator} store, {importer} import) fails rc1 with rotation guidance and intact store",
                case.result.rc == 1 and not case.result.timed_out
                and case.result.err.count(
                    "[-] SocketAutoFirma nickname holds a different certificate in:"
                ) == 1
                and f"[-] SocketAutoFirma nickname holds a different certificate in: {store}" in case.result.err
                and all(line in case.result.err for line in help_lines)
                and not mutation_records(recs)
                and snapshot_tree(store) == before
                and entries is not None and entries.get("SocketAutoFirma") == "C,,"
                and fp == S.cas["oldca"][1]
                and list(case.tmp.iterdir()) == [],
                f"rc={case.result.rc} err={case.result.err!r} entries={entries} fp={fp}",
            )

            tag = f"t21-othernick-{creator}-{importer}"
            home = S.new_home(tag)
            S.prep_state(home)
            S.place_ca(home, "canonical")
            t = S.new_tmp(tag)
            store = home / ".pki" / "nssdb"
            init_store_with_cert(S, store, creator, importer,
                                 "OtherRoot", "canonical", "C,,", home, t)
            before = snapshot_tree(store)
            case = S.run_setup_case(tag, home)
            recs = S.observe_records(case.observe_log)
            entries = S.list_certs(store, S.new_certutil, home, t)
            fp = S.export_fp(store, S.new_certutil, "OtherRoot", home, t)
            check(
                f"T21 structural same DER other nickname ({creator} store, {importer} import) fails rc1 without rotation guidance",
                case.result.rc == 1 and not case.result.timed_out
                and f"Certificate already present under another nickname in: {store}" in case.result.err
                and "If you regenerated the AutoFirma CA" not in case.result.err
                and not mutation_records(recs)
                and snapshot_tree(store) == before
                and entries is not None and "SocketAutoFirma" not in entries
                and entries.get("OtherRoot") == "C,,"
                and fp == canonical_fp,
                f"rc={case.result.rc} err={case.result.err!r} entries={entries} fp={fp}",
            )


def test_t21_protected_old_new(S):
    pw = "T21-PROTECTED-OLD-NEW-PASSWORD-SENTINEL"
    tag = "t21-protected-old-new"
    home = S.new_home(tag)
    S.prep_state(home)
    S.place_ca(home, "canonical")
    t = S.new_tmp(tag)
    store = home / ".pki" / "nssdb"
    pf = make_protected_store(S, store, pw, home, t, certutil=S.old_certutil)
    S.add_cert(store, S.new_certutil, "SocketAutoFirma", S.cas["canonical"][0],
               home, t, passfile=str(pf))
    before = snapshot_tree(store)
    old_entries0, old_fp0 = socket_state(
        S, store, S.old_certutil, home, t, passfile=str(pf)
    )
    new_entries0, new_fp0 = socket_state(
        S, store, S.new_certutil, home, t, passfile=str(pf)
    )
    wrapper = S.wrapper_copy(tag)
    java_log = S.new_logdir(tag + "-java")
    observe_log = S.new_logdir(tag + "-observe")
    tmp = S.new_tmp(tag + "-run")
    env = S.env(
        home, tmp, java_log=java_log, observe_log=observe_log,
        extra={"CERTUTIL_OBSERVE_OLD_HIDE_TRUST_DB": str(store)},
    )
    state = {"answered": 0, "prompts": []}

    def responder(err_b, _out_b, _tty_b):
        matches = re.findall(rb"\[i\] NSS database password for .*?: ", err_b)
        if len(matches) > state["answered"]:
            idx = state["answered"]
            state["answered"] += 1
            state["prompts"].append(matches[idx])
            return pw.encode() + b"\n"
        return None

    result = S.pty.run_pty(
        [S.bash, str(wrapper)], env, cwd=str(home),
        responder=responder, timeout=30,
    )
    recs = S.observe_records(observe_log)
    simulated = S.observe_simulated(observe_log)
    export_recs = inspect_export_records(recs, store)
    combined = result.stdout.decode("utf-8", "replace") + result.stderr.decode("utf-8", "replace")
    combined_bytes = (
        result.stdout + result.stderr + result.tty
        + (observe_log / "observe.records").read_bytes()
    )
    check(
        "T21 protected OLD store with NEW C,, import and simulated hidden trust: one prompt, rc0 already trusted, same 0600 passfile for OLD+NEW exports, cleaned",
        result.rc == 0 and not result.timed_out
        and state["answered"] == 1 and len(state["prompts"]) == 1
        and str(store).encode() in state["prompts"][0]
        and "[+] already trusted in:" in combined
        and old_entries0 is not None
        and old_entries0.get("SocketAutoFirma") in ("C,,", ",,")
        and old_fp0 == S.cas["canonical"][1]
        and new_entries0 is not None
        and new_entries0.get("SocketAutoFirma") == "C,,"
        and new_fp0 == S.cas["canonical"][1]
        and [r["id"] for r in export_recs] == ["old", "new"]
        and ("hide-trust", "old", "-L", f"sql:{store}") in simulated
        and all(r["passfile"] not in ("/dev/null", "") for r in export_recs)
        and len({r["passfile"] for r in export_recs}) == 1
        and all(r["mode"] == "600" for r in export_recs)
        and all(
            r["mode"] == "600" for r in recs
            if r["passfile"] not in ("/dev/null", "")
        )
        and not mutation_records(recs)
        and snapshot_tree(store) == before
        and pw.encode() not in combined_bytes
        and list(tmp.iterdir()) == []
        and result.echo_restored and result.echo_disabled_seen,
        f"rc={result.rc} timed_out={result.timed_out} prompts={state['answered']} "
        f"err={result.stderr!r} exports={[(r['id'], r['passfile'], r['mode']) for r in export_recs]} "
        f"simulated={simulated} tmp={list(tmp.iterdir())}",
    )


def test_t21_inspect_failure(S):
    tag = "t21-inspect-failure"
    home = S.new_home(tag)
    S.prep_state(home)
    S.place_ca(home, "canonical")
    t = S.new_tmp(tag)
    store = home / ".pki" / "nssdb"
    init_store_with_cert(S, store, "old", "new", "SocketAutoFirma",
                         "canonical", "P,,", home, t)
    before = snapshot_tree(store)
    case = S.run_setup_case(
        tag, home,
        extra={"CERTUTIL_OBSERVE_FAIL_INSPECT_NEW_DB": str(store)},
        timeout=30,
    )
    recs = S.observe_records(case.observe_log)
    failures = S.observe_failures(case.observe_log)
    exports = inspect_exports(recs, store)
    check(
        "T21 injected NEW second inspection failure: fired, rc1, store intact, zero mutations",
        case.result.rc == 1 and not case.result.timed_out
        and failures == [("new", "-L", f"sql:{store}")]
        and f"Cannot inspect NSS database: {store}" in case.result.err
        and exports == ["old", "new"]
        and not mutation_records(recs)
        and snapshot_tree(store) == before
        and list(case.tmp.iterdir()) == [],
        f"rc={case.result.rc} err={case.result.err!r} failures={failures} "
        f"exports={exports} recs={[(r['id'], r['op']) for r in recs]}",
    )


def test_t21_rotation(S):
    canonical_fp = S.cas["canonical"][1]
    tag = "t21-rotation"
    home = S.new_home(tag)
    S.prep_state(home)
    S.place_ca(home, "canonical")
    t = S.new_tmp(tag)
    store = home / ".pki" / "nssdb"
    S.init_sql(store, S.old_certutil, home, t)
    S.add_cert(store, S.old_certutil, "SocketAutoFirma", S.cas["oldca"][0], home, t)
    S.add_cert(store, S.old_certutil, "UnrelatedCA", S.cas["unrelated"][0], home, t)
    before = snapshot_tree(store)
    case = S.run_setup_case(tag, home)
    recs = S.observe_records(case.observe_log)
    expected_lines = [
        f"[-] SocketAutoFirma nickname holds a different certificate in: {store}",
        *[f"[i] {line}" for line in rotation_help_lines(S, store)],
    ]
    positions = [case.result.err.find(line) for line in expected_lines]
    entries = S.list_certs(store, S.new_certutil, home, t)
    fp = S.export_fp(store, S.new_certutil, "SocketAutoFirma", home, t)
    check(
        "T21 rotation rejection rc1 emits exact escaped removal guidance and leaves store intact",
        case.result.rc == 1 and not case.result.timed_out
        and all(pos >= 0 for pos in positions)
        and positions == sorted(positions)
        and case.result.err.count(
            "[-] SocketAutoFirma nickname holds a different certificate in:"
        ) == 1
        and not mutation_records(recs)
        and snapshot_tree(store) == before
        and entries is not None and entries.get("SocketAutoFirma") == "C,,"
        and entries.get("UnrelatedCA") == "C,,"
        and fp == S.cas["oldca"][1],
        f"rc={case.result.rc} err={case.result.err!r} positions={positions} "
        f"entries={entries} fp={fp}",
    )

    r = S.tool_run(
        [S.new_certutil, "-D", "-d", f"sql:{store}", "-n", "SocketAutoFirma"],
        home, t,
    )
    entries_removed = S.list_certs(store, S.new_certutil, home, t)
    fp_removed = S.export_fp(store, S.new_certutil, "SocketAutoFirma", home, t)
    check(
        "T21 rotation test removes only obsolete SocketAutoFirma entry",
        r.returncode == 0
        and entries_removed is not None
        and "SocketAutoFirma" not in entries_removed
        and entries_removed.get("UnrelatedCA") == "C,,"
        and fp_removed is None,
        f"rc={r.returncode} err={r.stderr!r} entries={entries_removed} fp={fp_removed}",
    )

    case2 = S.run_setup_case(tag + "-install", home)
    recs2 = S.observe_records(case2.observe_log)
    installs = [r for r in recs2 if r["op"] == "-A"]
    old_entries2, old_fp2 = socket_state(S, store, S.old_certutil, home, t)
    new_entries2, new_fp2 = socket_state(S, store, S.new_certutil, home, t)
    after_install = snapshot_tree(store)
    check(
        "T21 rotation re-run installs new CA with exactly one -A, new DER and C,,",
        case2.result.rc == 0 and not case2.result.timed_out
        and len(installs) == 1
        and not [r for r in recs2 if r["op"] in ("-D", "-M")]
        and old_entries2 is not None and old_entries2.get("SocketAutoFirma") == "C,,"
        and old_entries2.get("UnrelatedCA") == "C,,"
        and old_fp2 == canonical_fp
        and new_entries2 is not None and new_entries2.get("SocketAutoFirma") == "C,,"
        and new_entries2.get("UnrelatedCA") == "C,,"
        and new_fp2 == canonical_fp
        and list(case2.tmp.iterdir()) == [],
        f"rc={case2.result.rc} err={case2.result.err!r} installs={len(installs)} "
        f"old={old_entries2}/{old_fp2} new={new_entries2}/{new_fp2}",
    )

    case3 = S.run_setup_case(tag + "-idempotent", home)
    recs3 = S.observe_records(case3.observe_log)
    combined3 = case3.result.out + case3.result.err
    old_entries3, old_fp3 = socket_state(S, store, S.old_certutil, home, t)
    new_entries3, new_fp3 = socket_state(S, store, S.new_certutil, home, t)
    check(
        "T21 rotation third run reports already trusted with zero writes",
        case3.result.rc == 0 and not case3.result.timed_out
        and combined3.count("[+] already trusted in:") == 1
        and not mutation_records(recs3)
        and snapshot_tree(store) == after_install
        and old_entries3 == old_entries2 and old_fp3 == canonical_fp
        and new_entries3 == new_entries2 and new_fp3 == canonical_fp
        and list(case3.tmp.iterdir()) == [],
        f"rc={case3.result.rc} err={case3.result.err!r} recs={[(r['op']) for r in recs3]}",
    )

    tag = "t21-rotation-weird"
    home = S.new_home(tag)
    S.prep_state(home)
    S.place_ca(home, "canonical")
    t = S.new_tmp(tag)
    weird_name = "profile with space \"double\" and 'single'\nand newline"
    store = home / ".mozilla" / "firefox" / "profiles" / weird_name
    S.init_sql(store, S.old_certutil, home, t)
    S.add_cert(store, S.old_certutil, "SocketAutoFirma", S.cas["oldca"][0], home, t)
    before_weird = snapshot_tree(store)
    case = S.run_setup_case(tag, home, timeout=30)
    recs = S.observe_records(case.observe_log)
    expected_cmd = removal_command_line(S, store)
    expected_lines = [
        f"[-] SocketAutoFirma nickname holds a different certificate in: {store}",
        *[f"[i] {line}" for line in rotation_help_lines(S, store)],
    ]
    entries = S.list_certs(store, S.new_certutil, home, t)
    fp = S.export_fp(store, S.new_certutil, "SocketAutoFirma", home, t)
    check(
        "T21 rotation weird path guidance escapes spaces/quotes/newline without executing",
        case.result.rc == 1 and not case.result.timed_out
        and all(line in case.result.err for line in expected_lines)
        and "\n" not in expected_cmd
        and not mutation_records(recs)
        and snapshot_tree(store) == before_weird
        and entries is not None and entries.get("SocketAutoFirma") == "C,,"
        and fp == S.cas["oldca"][1],
        f"rc={case.result.rc} err={case.result.err!r} expected_cmd={expected_cmd!r} "
        f"entries={entries} fp={fp}",
    )


def test_t22(S):
    for tag, rel in (
        ("t22-dbm-firefox", ".mozilla/firefox/profiles/dbm"),
        ("t22-dbm-pki", ".pki/nssdb"),
    ):
        home = S.new_home(tag)
        S.prep_state(home)
        S.place_ca(home, "canonical")
        t = S.new_tmp(tag)
        dbm_dir = home / rel
        r = S.init_dbm(dbm_dir, S.old_certutil, home, t)
        check(f"T22 ({tag}) legacy DBM fixture creation with real certutil",
              r.returncode == 0 and (dbm_dir / "cert8.db").is_file()
              and not (dbm_dir / "cert9.db").exists(),
              f"rc={r.returncode} err={r.stderr!r} files={list(dbm_dir.iterdir()) if dbm_dir.exists() else []}")
        before = snapshot_tree(dbm_dir)
        case = S.run_setup_case(tag, home)
        recs = S.observe_records(case.observe_log)
        check(f"T22 ({tag}) DBM-only warns exactly, fails no-target rc1, creates no cert9.db",
              case.result.rc == 1 and not case.result.timed_out
              and "[*] Legacy NSS DBM database is unsupported; skipping." in case.result.err
              and "[-] No supported NSS databases found" in case.result.err
              and recs == []
              and not (dbm_dir / "cert9.db").exists()
              and not (dbm_dir / "key4.db").exists()
              and snapshot_tree(dbm_dir) == before,
              f"rc={case.result.rc} err={case.result.err!r} recs={recs}")

    # Both cert8.db and cert9.db in one profile: SQL is processed.
    tag = "t22-both-dbm-sql"
    home = S.new_home(tag)
    S.prep_state(home)
    S.place_ca(home, "canonical")
    t = S.new_tmp(tag)
    store = home / ".mozilla" / "firefox" / "profiles" / "both"
    S.init_sql(store, S.old_certutil, home, t)
    (store / "cert8.db").write_bytes(b"legacy cert8 alongside SQL fixture\n")
    cert8_before = sha256_file(store / "cert8.db")
    case = S.run_setup_case(tag, home)
    entries, fp = socket_state(S, store, S.new_certutil, home, t)
    check("T22 profile with both cert8.db and cert9.db processes SQL store",
          case.result.rc == 0 and not case.result.timed_out
          and "[*] Legacy NSS DBM database is unsupported; skipping." not in case.result.err
          and entries is not None and entries.get("SocketAutoFirma") == "C,,"
          and fp == S.cas["canonical"][1]
          and sha256_file(store / "cert8.db") == cert8_before,
          f"rc={case.result.rc} err={case.result.err!r} entries={entries}")


def make_protected_store(S, db_dir, password, home, tmp, old_ca=None, certutil=None):
    certutil = certutil or S.old_certutil
    pf = S.make_passfile(password)
    Path(db_dir).mkdir(parents=True, mode=0o700, exist_ok=True)
    r = S.tool_run(
        [certutil, "-N", "-d", f"sql:{db_dir}", "-f", str(pf)], home, tmp
    )
    if r.returncode != 0:
        raise RuntimeError(f"protected certutil -N failed rc={r.returncode} err={r.stderr!r}")
    if old_ca is not None:
        S.add_cert(db_dir, certutil, "SocketAutoFirma", S.cas[old_ca][0],
                   home, tmp, passfile=str(pf))
    return pf


def test_t16_and_t25(S):
    secret_old = "T16-OLD-PASSWORD-SENTINEL"
    secret_wrong = "T16-WRONG-PASSWORD-SENTINEL"
    unused_secret = "T16-UNUSED-PASSWORD-SENTINEL"
    secrets = [secret_old, secret_wrong, unused_secret]

    # Non-TTY real protected store preserves old CA and trust.
    tag = "t16-notty"
    home = S.new_home(tag)
    S.prep_state(home)
    S.place_ca(home, "canonical")
    t = S.new_tmp(tag)
    store = home / ".pki" / "nssdb"
    pf = make_protected_store(S, store, secret_old, home, t, old_ca="oldca")
    before_store = snapshot_tree(store)
    case = S.run_setup_case(tag, home)
    recs = S.observe_records(case.observe_log)
    entries = S.list_certs(store, S.new_certutil, home, t, passfile=str(pf))
    fp = S.export_fp(store, S.new_certutil, "SocketAutoFirma", home, t, passfile=str(pf))
    check("T16/T25 real non-TTY protected store fails rc1 and preserves old CA C,,",
          case.result.rc == 1 and not case.result.timed_out
          and f"NSS database requires a password and stdin is not a terminal: {store}" in case.result.err
          and not [r for r in recs if r["op"] == "-A"]
          and entries is not None and entries.get("SocketAutoFirma") == "C,,"
          and fp == S.cas["oldca"][1]
          and snapshot_tree(store) == before_store,
          f"rc={case.result.rc} err={case.result.err!r} entries={entries} fp={fp}")

    # Protected store wrong password via PTY.
    tag = "t16-wrong-password"
    home = S.new_home(tag)
    S.prep_state(home)
    S.place_ca(home, "canonical")
    t = S.new_tmp(tag)
    store = home / ".pki" / "nssdb"
    pf = make_protected_store(S, store, secret_old, home, t, old_ca="oldca")
    wrapper = S.wrapper_copy(tag)
    java_log = S.new_logdir(tag + "-java")
    observe_log = S.new_logdir(tag + "-observe")
    tmp = S.new_tmp(tag + "-run")
    env = S.env(home, tmp, java_log=java_log, observe_log=observe_log)
    state = {"answered": 0}

    def wrong_responder(err_b, _out_b, _tty_b):
        matches = re.findall(rb"\[i\] NSS database password for .*?: ", err_b)
        if len(matches) > state["answered"]:
            state["answered"] += 1
            return secret_wrong.encode() + b"\n"
        return None

    result = S.pty.run_pty([S.bash, str(wrapper)], env, cwd=str(home),
                           responder=wrong_responder, timeout=25)
    recs = S.observe_records(observe_log)
    entries = S.list_certs(store, S.new_certutil, home, t, passfile=str(pf))
    fp = S.export_fp(store, S.new_certutil, "SocketAutoFirma", home, t, passfile=str(pf))
    logs_text = (result.stdout + result.stderr + result.tty
                 + (observe_log / "observe.records").read_bytes())
    check("T16 real wrong password via PTY fails rc1, preserves old CA C,,, temp 600 and cleaned",
          result.rc == 1 and not result.timed_out
          and state["answered"] == 1
          and b"Incorrect NSS password" in result.stderr
          and not [r for r in recs if r["op"] == "-A"]
          and any(r["op"] == "-K" and r["passfile"] not in ("/dev/null", "") and r["mode"] == "600"
                  for r in recs)
          and entries is not None and entries.get("SocketAutoFirma") == "C,,"
          and fp == S.cas["oldca"][1]
          and list(tmp.iterdir()) == []
          and all(s.encode() not in logs_text for s in secrets)
          and result.echo_restored,
          f"rc={result.rc} err={result.stderr!r} recs={[(r['op'],r['mode'],r['passfile']) for r in recs]}")

    tag = "t16-eof"
    home = S.new_home(tag)
    S.prep_state(home)
    S.place_ca(home, "canonical")
    t = S.new_tmp(tag)
    store = home / ".pki" / "nssdb"
    pf = make_protected_store(S, store, secret_old, home, t, old_ca="oldca")
    wrapper = S.wrapper_copy(tag)
    java_log = S.new_logdir(tag + "-java")
    observe_log = S.new_logdir(tag + "-observe")
    tmp = S.new_tmp(tag + "-run")
    env = S.env(home, tmp, java_log=java_log, observe_log=observe_log)
    state = {"answered": 0}

    def eof_responder(err_b, _out_b, _tty_b):
        matches = re.findall(rb"\[i\] NSS database password for .*?: ", err_b)
        if len(matches) > state["answered"]:
            state["answered"] += 1
            return b"\x04"
        return None

    result = S.pty.run_pty([S.bash, str(wrapper)], env, cwd=str(home),
                           responder=eof_responder, timeout=25)
    recs = S.observe_records(observe_log)
    entries = S.list_certs(store, S.new_certutil, home, t, passfile=str(pf))
    fp = S.export_fp(store, S.new_certutil, "SocketAutoFirma", home, t, passfile=str(pf))
    check("T16/T25 real EOF via PTY fails bounded rc1 and preserves old CA C,,",
          result.rc == 1 and not result.timed_out
          and state["answered"] == 1
          and b"NSS password entry canceled or empty" in result.stderr
          and not [r for r in recs if r["op"] == "-A"]
          and entries is not None and entries.get("SocketAutoFirma") == "C,,"
          and fp == S.cas["oldca"][1]
          and list(tmp.iterdir()) == []
          and result.echo_restored,
          f"rc={result.rc} timed_out={result.timed_out} err={result.stderr!r}")

    # Controlled -A import failure on a new target store while another root has old CA.
    tag = "t16-import-fault"
    home = S.new_home(tag)
    S.prep_state(home)
    S.place_ca(home, "canonical")
    t = S.new_tmp(tag)
    old_store = home / ".config" / "mozilla" / "firefox" / "profiles" / "oldstore"
    new_store = home / ".mozilla" / "firefox" / "profiles" / "newstore"
    S.init_sql(old_store, S.old_certutil, home, t)
    S.add_cert(old_store, S.old_certutil, "SocketAutoFirma", S.cas["oldca"][0], home, t)
    S.init_sql(new_store, S.old_certutil, home, t)
    new_before = snapshot_tree(new_store)
    case = S.run_setup_case(
        tag, home,
        extra={"CERTUTIL_OBSERVE_FAIL_A_SUBSTR": "newstore"},
        timeout=30,
    )
    recs = S.observe_records(case.observe_log)
    failures = S.observe_failures(case.observe_log)
    old_entries, old_fp = socket_state(S, old_store, S.new_certutil, home, t)
    new_entries = S.list_certs(new_store, S.new_certutil, home, t)
    check("T16 controlled -A failure reaches new target while preserving old CA C,,",
          case.result.rc == 1 and not case.result.timed_out
          and f"SocketAutoFirma nickname holds a different certificate in: {old_store}" in case.result.err
          and f"Could not install certificate in: {new_store}" in case.result.err
          and not [r for r in recs if r["op"] == "-A" and old_store.as_posix() in " ".join(r["args"])]
          and any(f[1] == "-A" and "newstore" in f[2] for f in failures)
          and any(r["op"] == "-A" and any("newstore" in a for a in r["args"]) for r in recs)
          and old_entries is not None and old_entries.get("SocketAutoFirma") == "C,,"
          and old_fp == S.cas["oldca"][1]
          and new_entries is not None and "SocketAutoFirma" not in new_entries
          and snapshot_tree(new_store) == new_before,
          f"rc={case.result.rc} err={case.result.err!r} failures={failures} new={new_entries} old={old_entries}")


def test_t20_real(S):
    pw1 = "T20-FIRST-STORE-PASSWORD-SENTINEL"
    pw2 = "T20-SECOND-STORE-PASSWORD-SENTINEL"
    secrets = [pw1, pw2]
    tag = "t20-protected-multi"
    home = S.new_home(tag)
    S.prep_state(home)
    S.place_ca(home, "canonical")
    t = S.new_tmp(tag)
    store1 = home / ".config" / "mozilla" / "firefox" / "profiles" / "prot1"
    store2 = home / ".mozilla" / "firefox" / "profiles" / "prot2"
    pf1 = make_protected_store(S, store1, pw1, home, t, certutil=S.old_certutil)
    pf2 = make_protected_store(S, store2, pw2, home, t, certutil=S.new_certutil)
    wrapper = S.wrapper_copy(tag)
    java_log = S.new_logdir(tag + "-java")
    observe_log = S.new_logdir(tag + "-observe")
    tmp = S.new_tmp(tag + "-run")
    env = S.env(
        home, tmp, java_log=java_log, observe_log=observe_log,
        extra={"CERTUTIL_OBSERVE_OLD_REJECT_AUTH_DB": str(store2)},
    )
    state = {"answered": 0, "prompts": []}

    def responder(err_b, _out_b, _tty_b):
        matches = re.findall(rb"\[i\] NSS database password for .*?: ", err_b)
        if len(matches) > state["answered"]:
            idx = state["answered"]
            prompt = matches[idx]
            state["answered"] += 1
            state["prompts"].append(prompt)
            if str(store1).encode() in prompt:
                return pw1.encode() + b"\n"
            if str(store2).encode() in prompt:
                return pw2.encode() + b"\n"
            return b"\n"
        return None

    result = S.pty.run_pty([S.bash, str(wrapper)], env, cwd=str(home),
                           responder=responder, timeout=40)
    recs = S.observe_records(observe_log)
    simulated = S.observe_simulated(observe_log)
    e1, fp1 = socket_state(S, store1, S.new_certutil, home, t, passfile=str(pf1))
    e2, fp2 = socket_state(S, store2, S.new_certutil, home, t, passfile=str(pf2))
    obs_bytes = (observe_log / "observe.records").read_bytes()
    combined = result.stdout + result.stderr + result.tty + obs_bytes
    joined_prompts = b" ".join(state["prompts"])
    check("T20 real protected stores with different passwords both trust C,, in one invocation",
          result.rc == 0 and not result.timed_out
          and state["answered"] == 2
          and str(store1).encode() in joined_prompts
          and str(store2).encode() in joined_prompts
          and e1 is not None and e1.get("SocketAutoFirma") == "C,,"
          and e2 is not None and e2.get("SocketAutoFirma") == "C,,"
          and fp1 == S.cas["canonical"][1]
          and fp2 == S.cas["canonical"][1],
          f"rc={result.rc} timed_out={result.timed_out} prompts={state['answered']} e1={e1} e2={e2} err={result.stderr!r}")
    check("T20 observe records temp password files mode 600 per store and no secrets",
          all(r["mode"] == "600" for r in recs if r["passfile"] not in ("/dev/null", ""))
          and any(r["op"] == "-A" and r["id"] == "old" and any(str(store1) in a for a in r["args"])
                  and r["passfile"] not in ("/dev/null", "") and r["mode"] == "600" for r in recs)
          and any(r["op"] == "-A" and r["id"] == "new" and any(str(store2) in a for a in r["args"])
                  and r["passfile"] not in ("/dev/null", "") and r["mode"] == "600" for r in recs)
          and ("reject-auth", "old", "-K", f"sql:{store2}") in simulated
          and sum(1 for r in recs if r["op"] == "-A") == 2
          and list(tmp.iterdir()) == []
          and all(s.encode() not in combined for s in secrets)
          and result.echo_restored and result.echo_disabled_seen,
          f"recs={[(r['op'], r['passfile'], r['mode']) for r in recs]} simulated={simulated} tmp={list(tmp.iterdir())}")


def test_t17_real(S):
    tag = "t17-real-canonical"
    home = S.new_home(tag)
    S.prep_state(home)
    for filename, ca in (
        ("Autofirma_ROOT.cer", "canonical"),
        ("autofirma_ROOT.cer", "lower"),
        ("AutoFirma_ROOT.cer", "mixed"),
    ):
        S.place_ca(home, ca, filename)
    t = S.new_tmp(tag)
    store = home / ".pki" / "nssdb"
    S.init_sql(store, S.old_certutil, home, t)
    case = S.run_setup_case(tag, home)
    entries, fp = socket_state(S, store, S.new_certutil, home, t)
    check("T17 real canonical CA wins over lower/mixed fallbacks",
          case.result.rc == 0 and not case.result.timed_out
          and entries is not None and entries.get("SocketAutoFirma") == "C,,"
          and fp == S.cas["canonical"][1]
          and len([r for r in S.observe_records(case.observe_log) if r["op"] == "-A"]) == 1,
          f"rc={case.result.rc} err={case.result.err!r} entries={entries} fp={fp}")

    tag = "t17-real-invalid-canonical"
    home = S.new_home(tag)
    app = S.prep_state(home)
    S.place_ca(home, "canonical", "Autofirma_ROOT.cer")
    (app / "Autofirma_ROOT.cer").write_bytes(b"invalid canonical DER\n")
    S.place_ca(home, "lower", "autofirma_ROOT.cer")
    t = S.new_tmp(tag)
    store = home / ".pki" / "nssdb"
    S.init_sql(store, S.old_certutil, home, t)
    before_store = snapshot_tree(store)
    case = S.run_setup_case(tag, home)
    entries = S.list_certs(store, S.new_certutil, home, t)
    check("T17 real invalid canonical fails without fallback or store mutation",
          case.result.rc == 1 and not case.result.timed_out
          and f"[-] Invalid DER root certificate: {app}/Autofirma_ROOT.cer" in case.result.err
          and S.observe_records(case.observe_log) == []
          and entries is not None and "SocketAutoFirma" not in entries
          and snapshot_tree(store) == before_store,
          f"rc={case.result.rc} err={case.result.err!r} entries={entries}")


def test_t18_real(S):
    tag = "t18-real-missing"
    home = S.new_home(tag)
    app = S.prep_state(home)
    t = S.new_tmp(tag)
    store = home / ".pki" / "nssdb"
    S.init_sql(store, S.old_certutil, home, t)
    before_store = snapshot_tree(store)
    case = S.run_setup_case(tag, home)
    entries = S.list_certs(store, S.new_certutil, home, t)
    check("T18 real missing CA fails with exact diagnostic and no mutation",
          case.result.rc == 1 and not case.result.timed_out
          and f"[-] Missing AutoFirma root certificate in: {app}" in case.result.err
          and S.observe_records(case.observe_log) == []
          and entries is not None and "SocketAutoFirma" not in entries
          and snapshot_tree(store) == before_store
          and list(case.tmp.iterdir()) == [],
          f"rc={case.result.rc} err={case.result.err!r} recs={S.observe_records(case.observe_log)}")

    tag = "t18-real-zero"
    home = S.new_home(tag)
    S.prep_state(home)
    S.place_ca(home, "canonical")
    case = S.run_setup_case(tag, home)
    check("T18 real zero targets fails rc1 and creates no SQL database",
          case.result.rc == 1 and not case.result.timed_out
          and "[-] No supported NSS databases found" in case.result.err
          and S.observe_records(case.observe_log) == []
          and not list(home.rglob("cert9.db"))
          and list(case.tmp.iterdir()) == [],
          f"rc={case.result.rc} err={case.result.err!r} cert9={list(home.rglob('cert9.db'))}")


def test_t19_real(S):
    tag = "t19-real-spaced-newline"
    home = S.new_home(tag)
    S.prep_state(home)
    S.place_ca(home, "canonical")
    t = S.new_tmp(tag)
    root = home / ".mozilla" / "firefox"
    store = root / "profiles" / "profile with space\nand newline"
    S.init_sql(store, S.old_certutil, home, t)
    S.add_cert(store, S.old_certutil, "UnrelatedCA", S.cas["unrelated"][0], home, t)
    case = S.run_setup_case(tag, home, timeout=30)
    entries, fp = socket_state(S, store, S.new_certutil, home, t)
    cert9_paths = sorted(str(p) for p in (home / ".mozilla").rglob("cert9.db"))
    check("T19 real spaced/newline NSS profile imports CA without parent DB creation",
          case.result.rc == 0 and not case.result.timed_out
          and entries is not None and entries.get("SocketAutoFirma") == "C,,"
          and entries.get("UnrelatedCA") == "C,,"
          and fp == S.cas["canonical"][1]
          and cert9_paths == [str(store / "cert9.db")]
          and not (root / "cert9.db").exists()
          and not (root / "profiles" / "cert9.db").exists(),
          f"rc={case.result.rc} err={case.result.err!r} entries={entries} cert9={cert9_paths}")


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--work", required=True)
    parser.add_argument("--fixtures", required=True)
    parser.add_argument("--bash", required=True)
    parser.add_argument("--coreutils", required=True)
    parser.add_argument("--diffutils", required=True)
    parser.add_argument("--findutils", required=True)
    parser.add_argument("--util-linux", required=True)
    parser.add_argument("--wrapper-setup", required=True)
    parser.add_argument("--jars", required=True)
    parser.add_argument("--version", required=True)
    parser.add_argument("--openssl", required=True)
    parser.add_argument("--old-certutil", required=True)
    parser.add_argument("--new-certutil", required=True)
    parser.add_argument("--pty-helper", required=True)
    args = parser.parse_args()

    S = Suite(args)
    tests = [
        ("T21", test_t21),
        ("T21 compat", test_t21_compat),
        ("T21 protected old-new", test_t21_protected_old_new),
        ("T21 inspect failure", test_t21_inspect_failure),
        ("T21 rotation", test_t21_rotation),
        ("T22", test_t22),
        ("T16/T25", test_t16_and_t25),
        ("T20", test_t20_real),
        ("T17", test_t17_real),
        ("T18", test_t18_real),
        ("T19", test_t19_real),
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
