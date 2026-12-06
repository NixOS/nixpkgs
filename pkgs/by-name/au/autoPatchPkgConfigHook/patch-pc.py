# Replaces dependencies in pc files with their absolute paths
#
# Usage: python patch-pc.py /path/to/pkgconf libfoo.pc
# The tool writes patched .pc file to the stdout

from subprocess import check_output
from pathlib import Path
import sys
import re

# pkg-config stanzas can extend across lines. For example:
#
# Requires: thing1, \
#     thing2, \
#     thing3
# Cflags: blah
#
# https://github.com/pkgconf/pkgconf/blob/d81b4731d6efb33ad971a7936be449d705bb1ae9/tests/lib-sbom/meta_package.pc#L5
LINE_SEP = re.compile(r"(?<!\\)\n")

# Make it a template just to make
# sure we don't pick up something from the
# derivation environment
pkgconf_bin = "@PKG_CONFIG_BIN@"


def run_pkgconf(*args: str) -> str:
    result = check_output([pkgconf_bin, "--print-errors", *args], text=True)
    return result.rstrip()


# Use --variable=pcfiledir to get the dir, then append the name and extension.
# This is backwards compatible with pkg-config
def get_path(name: str) -> str:
    return run_pkgconf("--variable=pcfiledir", name) + f"/{name}.pc"


# Get the requires list. Notably this ignores items that
# are commented out
# https://github.com/pkgconf/pkgconf/blob/d81b4731d6efb33ad971a7936be449d705bb1ae9/tests/lib1/comments-in-fields.pc#L5
def list_requires(file: str, private: bool) -> list[str]:
    return run_pkgconf(
        f"--print-requires{'-private' if private else ''}", file
    ).splitlines()

# For each file, print a newline-seperated of the paths to the pkg-config files.
def main(pc_file: str):
    with open(pc_file, "r") as f:
        for line in LINE_SEP.split(f.read()):
            if line.lstrip().startswith("Requires:"):
                private = False
            elif line.lstrip().startswith("Requires.private:"):
                private = True
            elif line.lstrip().startswith("Requires.internal:"):
                private = True
            else:
                continue

            modules = list_requires(pc_file, False)
            paths = map(get_path, modules)
            print("\0".join(paths))


if __name__ == "__main__":
    main(sys.argv[1])
