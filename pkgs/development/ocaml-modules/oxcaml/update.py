#!/usr/bin/env nix-shell
#!nix-shell -i python3 -p python3 nix nixfmt
"""Update the OxCaml package set from oxcaml/opam-repository ("oxopam").

    ./update.py OXOPAM_REV COMPILER_VERSION [--preview SET] [--add PKG...]

e.g.

    ./update.py 5ff118a6d20fc726ca45ec51f8b2d72428c096dd 5.4.0-ox9 \\
      --preview 'v0.18~preview.133.03+642'

Rewrites, relative to this directory:

  - opam-repository.nix: the oxopam pin.
  - patch-sets.nix: each entry moves to the newest recipe of its package that
    accepts oxcaml-compiler COMPILER_VERSION (Jane Street entries move to the
    preview set).
  - ../janestreet/0.18-oxcaml.nix: every package gets the preview set's rev,
    hash and synopsis. Dependencies are updated by applying only the
    difference between the old and new preview sets' opam files, so
    hand-written changes (patches, doCheck, comments) are kept. Jane Street
    packages the new set requires are added, as are those named by --add.
  - overrides.nix: the Jane Street version date.

Recipes whose version changed are listed at the end: their src in
overrides.nix (and anything else they need) has to be updated by hand. Build
the set afterwards; this script does not build anything.
"""

import argparse
import concurrent.futures
import functools
import json
import os
import re
import subprocess
import sys
import urllib.request

HERE = os.path.dirname(os.path.abspath(__file__))
OPAM_REPOSITORY = os.path.join(HERE, "opam-repository.nix")
PATCH_SETS = os.path.join(HERE, "patch-sets.nix")
JANE = os.path.join(HERE, "..", "janestreet", "0.18-oxcaml.nix")
OVERRIDES = os.path.join(HERE, "overrides.nix")

# Libraries that only matter at build time; everything else a package's opam
# file depends on is propagated (dune records the full library closure).
BUILD_ONLY = {"dune-configurator"}

# opam's virtual packages: system libraries and parts of the compiler.
SYSTEM = re.compile(r"(conf|base)-")


def sh(*args):
    return subprocess.run(args, check=True, capture_output=True, text=True).stdout.strip()


def prefetch(url):
    """Unpacked-tarball hash, as fetchFromGitHub computes it, plus store path."""
    out = sh("nix-prefetch-url", "--unpack", "--print-path", url).splitlines()
    return sh("nix", "hash", "convert", "--hash-algo", "sha256", "--to", "sri", out[0]), out[1]


# -- opam --------------------------------------------------------------------


def vercmp(a, b):
    """opam (Debian) version ordering."""

    def order(c):
        return -1 if c == "~" else (ord(c) if c.isalpha() else ord(c) + 256)

    i = j = 0
    while i < len(a) or j < len(b):
        na = nb = ""
        while i < len(a) and not a[i].isdigit():
            na += a[i]
            i += 1
        while j < len(b) and not b[j].isdigit():
            nb += b[j]
            j += 1
        for k in range(max(len(na), len(nb))):
            ca = order(na[k]) if k < len(na) else (1 if nb[k] == "~" else 0)
            cb = order(nb[k]) if k < len(nb) else (1 if na[k] == "~" else 0)
            if ca != cb:
                return -1 if ca < cb else 1
        da = db = ""
        while i < len(a) and a[i].isdigit():
            da += a[i]
            i += 1
        while j < len(b) and b[j].isdigit():
            db += b[j]
            j += 1
        if int(da or 0) != int(db or 0):
            return -1 if int(da or 0) < int(db or 0) else 1
    return 0


class Oxopam:
    def __init__(self, root):
        self.root = os.path.join(root, "packages")

    def opam(self, pkg, ver):
        f = os.path.join(self.root, pkg, f"{pkg}.{ver}", "opam")
        return open(f).read() if os.path.exists(f) else None

    def versions(self, pkg):
        d = os.path.join(self.root, pkg)
        vs = [x[len(pkg) + 1 :] for x in os.listdir(d) if x.startswith(pkg + ".")] if os.path.isdir(d) else []
        return sorted(vs, key=functools.cmp_to_key(vercmp))

    @staticmethod
    def field(text, name):
        m = re.search(r"^" + name + r":\s*(\[[^\n]*\]$|\[.*?^\]|[^\n]*)", text, re.S | re.M)
        return m.group(1) if m else ""

    @classmethod
    def accepts(cls, text, compiler):
        """Whether the opam file allows oxcaml-compiler COMPILER."""

        def holds(formula):
            f = re.sub(
                r'(<=|>=|!=|<|>|=)\s*"([^"]+)"',
                lambda m: str(
                    {
                        "<": lambda c: c < 0,
                        "<=": lambda c: c <= 0,
                        ">": lambda c: c > 0,
                        ">=": lambda c: c >= 0,
                        "=": lambda c: c == 0,
                        "!=": lambda c: c != 0,
                    }[m.group(1)](vercmp(compiler, m.group(2)))
                ),
                re.sub(r"\b(post|build)\b", "True", formula),
            )
            return eval(f.replace("&", " and ").replace("|", " or "), {}, {})

        for c in re.findall(r'"oxcaml-compiler"\s*\{([^}]*)\}', cls.field(text, "conflicts")):
            if holds(c):
                return False
        for c in re.findall(r'"oxcaml-compiler"\s*\{([^}]*)\}', cls.field(text, "depends")):
            if not holds(c):
                return False
        return True

    @classmethod
    def patches(cls, text):
        seen = []
        for n in re.findall(r'"([^"]+)"', cls.field(text, "patches")):
            if n not in seen:
                seen.append(n)
        return seen

    @classmethod
    def deps(cls, text):
        """Non-test, non-doc dependencies, minus ocaml and dune."""
        out = {}
        for line in cls.field(text, "depends").splitlines():
            m = re.match(r'\s*\[?\s*"([^"]+)"\s*(\{[^}]*\})?', line)
            if not m or m.group(1) in ("ocaml", "dune") or SYSTEM.match(m.group(1)):
                continue
            if re.search(r"with-test|with-doc|with-dev-setup", m.group(2) or ""):
                continue
            out[m.group(1)] = m.group(2) or ""
        return out

    @classmethod
    def system_deps(cls, text):
        return sorted(set(re.findall(r'"(conf-[^"]+)"', cls.field(text, "depends"))))

    @staticmethod
    def synopsis(text, default):
        m = re.search(r'^synopsis:\s*"((?:[^"\\]|\\.)*)"', text, re.M)
        s = m.group(1).strip().rstrip(".").replace('\\"', '"') if m else default
        return s.replace("\\", "\\\\").replace('"', '\\"').replace("${", "\\${")

    @staticmethod
    def github_rev(text):
        m = re.search(r"github\.com/janestreet/([^/]+)/archive/([0-9a-f]{40})\.tar\.gz", text)
        return m.group(2) if m else None


# -- opam-repository.nix and patch-sets.nix -----------------------------------


def update_pin(rev):
    s = open(OPAM_REPOSITORY).read()
    sri, path = prefetch(f"https://github.com/oxcaml/opam-repository/archive/{rev}.tar.gz")
    s = re.sub(r'rev = "[0-9a-f]+";', f'rev = "{rev}";', s, count=1)
    s = re.sub(r'hash = "sha256-[^"]+";', f'hash = "{sri}";', s, count=1)
    open(OPAM_REPOSITORY, "w").write(s)
    return path


def update_patch_sets(ox, compiler, preview, extra):
    """extra: {key: pkg} for Jane Street packages that need a patch set."""
    text = open(PATCH_SETS).read()
    header = text[: text.index("{\n")]
    entries = re.findall(r'^  (\S+) = \{\n    dir = "([^"]+)";', text, re.M)
    known = {k for k, _ in entries}
    entries += [(k, f"{p}/{p}.{preview}") for k, p in sorted(extra.items()) if k not in known]
    lines, changed = [header + "{"], []
    for key, d in entries:
        pkg, old = d.split("/")
        old_ver = old[len(pkg) + 1 :]
        if "~preview" in old_ver:
            ver = preview
            if ox.opam(pkg, ver) is None:
                sys.exit(f"{pkg} is not in {preview}")
        else:
            usable = [v for v in ox.versions(pkg) if "+ox" in v and ox.accepts(ox.opam(pkg, v), compiler)]
            if not usable:
                sys.exit(f"no {pkg} recipe accepts oxcaml-compiler {compiler}; drop {key} from patch-sets.nix")
            ver = usable[-1]
        if ver != old_ver and "~preview" not in old_ver:
            changed.append(f"{pkg}: {old_ver} -> {ver}")
        names = ox.patches(ox.opam(pkg, ver))
        for n in names:
            if not os.path.exists(os.path.join(ox.root, pkg, f"{pkg}.{ver}", "files", n)):
                sys.exit(f"{pkg}.{ver}: missing patch {n}")
        lines += [f"  {key} = {{", f'    dir = "{pkg}/{pkg}.{ver}";']
        if names:
            lines += ["    patches = ["] + [f'      "{n}"' for n in names] + ["    ];"]
        else:
            lines.append("    patches = [ ];")
        lines.append("  };")
    open(PATCH_SETS, "w").write("\n".join(lines + ["}"]) + "\n")
    return changed


# -- janestreet/0.18-oxcaml.nix -----------------------------------------------

# An entry, with the comment lines directly above it.
ENTRY = re.compile(r"((?:^  #[^\n]*\n)*)^  ([A-Za-z0-9_\-]+) = janePackage \{\n(.*?)^  \};\n", re.S | re.M)


def get_list(body, attr):
    m = re.search(r"^    " + attr + r" = \[\n(.*?)^    \];\n", body, re.S | re.M)
    return m.group(1).split() if m else []


def set_list(body, attr, items):
    items = sorted(set(items))
    block = f"    {attr} = [\n" + "".join(f"      {i}\n" for i in items) + "    ];\n" if items else ""
    m = re.search(r"^    " + attr + r" = \[\n.*?^    \];\n", body, re.S | re.M)
    if m:
        return body[: m.start()] + block + body[m.end() :]
    return body + block


def update_jane(ox, preview, add=()):
    src = open(JANE).read()
    old = re.search(r"v0\.18~preview\.[0-9.+]+[0-9]", src).group(0)
    found = list(ENTRY.finditer(src))
    pre, post = src[: found[0].start()], src[found[-1].end() :]
    entries = {m.group(2): m.group(3) for m in found}
    comments = {m.group(2): m.group(1) for m in found}
    pname = {n: re.search(r'pname = "([^"]+)"', b).group(1) for n, b in entries.items()}
    ours = set(pname.values())

    # Packages outside the preview set (spawn) are recipes, not janePackages
    # pinned to the set: leave them alone.
    in_set = {n for n, p in pname.items() if ox.opam(p, preview)}

    # New packages: the preview-set closure of everything our packages need.
    for p in add:
        if ox.opam(p, preview) is None:
            sys.exit(f"{p} is not in {preview}")
    todo = list(add) + [d for n in in_set for d in ox.deps(ox.opam(pname[n], preview))]
    new = set()
    while todo:
        p = todo.pop()
        if p in ours or p in new or ox.opam(p, preview) is None:
            continue
        new.add(p)
        todo += ox.deps(ox.opam(p, preview))

    revs = {p: ox.github_rev(ox.opam(p, preview)) for p in {pname[n] for n in in_set} | new}
    with concurrent.futures.ThreadPoolExecutor(12) as pool:
        hashes = dict(
            zip(
                revs,
                pool.map(
                    lambda p: prefetch(f"https://github.com/janestreet/{p}/archive/{revs[p]}.tar.gz")[0],
                    revs,
                ),
            )
        )

    out, needs_patches = {}, {}

    def add_patches(p, body):
        if ox.patches(ox.opam(p, preview)) and "patches =" not in body:
            key = p.replace("-", "_")
            needs_patches[key] = p
            body = re.sub(
                r"(    meta\.description = [^\n]*\n)", rf"\1    patches = patchesFor patchSets.{key};\n", body, count=1
            )
        return body

    for n, body in entries.items():
        p = pname[n]
        if n not in in_set:
            out[n] = body
            continue
        o, nw = ox.opam(p, old), ox.opam(p, preview)
        body = re.sub(r'rev = "[0-9a-f]+";', f'rev = "{revs[p]}";', body)
        body = re.sub(r'hash = "sha256-[^"]+";', f'hash = "{hashes[p]}";', body)
        body = re.sub(r'meta\.description = "(?:[^"\\]|\\.)*";', f'meta.description = "{ox.synopsis(nw, p)}";', body)
        do, dn = (ox.deps(o) if o else {}), ox.deps(nw)
        prop, bld = get_list(body, "propagatedBuildInputs"), get_list(body, "buildInputs")
        for d in dn.keys() - do.keys():
            (bld if d in BUILD_ONLY else prop).append(d)
        for d in do.keys() - dn.keys():
            prop = [x for x in prop if x != d]
            bld = [x for x in bld if x != d]
        body = set_list(body, "buildInputs", bld)
        body = set_list(body, "propagatedBuildInputs", prop)
        out[n] = add_patches(p, body)
    for p in new:
        text = ox.opam(p, preview)
        deps = ox.deps(text)
        body = (
            f'    pname = "{p}";\n    rev = "{revs[p]}";\n    hash = "{hashes[p]}";\n'
            f'    meta.description = "{ox.synopsis(text, p)}";\n'
        )
        body = set_list(body, "buildInputs", [d for d in deps if d in BUILD_ONLY])
        body = set_list(body, "propagatedBuildInputs", [d for d in deps if d not in BUILD_ONLY])
        out[p] = add_patches(p, body)

    order = sorted(out, key=lambda s: s.lower().replace("-", "_"))
    text = pre + "\n".join(f"{comments.get(n, '')}  {n} = janePackage {{\n{out[n]}  }};\n" for n in order) + post
    text = text.replace(old, preview)
    open(JANE, "w").write(text)
    return old, sorted(new), revs, needs_patches


def update_version_date(revs, old, preview):
    p = "base" if "base" in revs else next(iter(revs))
    with urllib.request.urlopen(f"https://api.github.com/repos/janestreet/{p}/commits/{revs[p]}") as r:
        date = json.load(r)["commit"]["committer"]["date"][:10]
    for f in (JANE, OVERRIDES):
        s = open(f).read()
        s = re.sub(r"0\.18\.0-unstable-\d{4}-\d{2}-\d{2}", f"0.18.0-unstable-{date}", s)
        s = s.replace(old, preview)
        open(f, "w").write(s)
    return date


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("oxopam_rev", help="oxcaml/opam-repository commit")
    ap.add_argument("compiler", help="oxcaml version, e.g. 5.4.0-ox9")
    ap.add_argument("--preview", help="Jane Street preview set (default: keep the current one)")
    ap.add_argument("--add", nargs="+", default=[], metavar="PKG", help="Jane Street packages to add to the set")
    args = ap.parse_args()

    root = update_pin(args.oxopam_rev)
    ox = Oxopam(root)
    preview = args.preview or re.search(r"v0\.18~preview\.[0-9.+]+[0-9]", open(JANE).read()).group(0)

    old, new, revs, needs_patches = update_jane(ox, preview, args.add)
    changed = update_patch_sets(ox, args.compiler, preview, needs_patches)
    date = update_version_date(revs, old, preview)
    sh("nixfmt", PATCH_SETS, JANE, OVERRIDES, OPAM_REPOSITORY)

    print(f"Jane Street: {old} -> {preview}, 0.18.0-unstable-{date}")
    if new:
        print("added: " + " ".join(new))
    system = {p: ox.system_deps(ox.opam(p, preview)) for p in new}
    if any(system.values()):
        print("system libraries to add by hand:")
        for p in sorted(p for p in system if system[p]):
            print(f"  {p}: " + " ".join(system[p]))
    if changed:
        print("recipes that changed version; update their src in overrides.nix:")
        for c in changed:
            print("  " + c)
    print("Now build oxcamlPackages.janeStreet and the packages in overrides.nix.")


if __name__ == "__main__":
    main()
