"""
Print, NUL-separated, every path under the given directories in the order
they should be put into a nixpkgs tarball.

This prints, in order:
    - directory names
    - all but .nix files, sorted by file extension, then by name, then by path
    - all .nix files, sorted by path
"""

import itertools
import os
import sys


def file_key(path: str) -> tuple[int, str, str, str]:
    name = os.path.basename(path)
    ext = os.path.splitext(name)[1]
    if ext == ".nix":
        return (1, "", "", path)
    return (0, ext, name, path)


def main() -> None:
    dirs: list[str] = []
    files: list[str] = []
    for arg in sys.argv[1:]:
        for dirpath, dirnames, filenames in os.walk(arg, onerror=sys.exit):
            dirs.append(dirpath)
            files.extend(os.path.join(dirpath, name) for name in filenames)
            # os.walk() includes symlinks to directories in dirnames, but
            # doesn't follow them.
            for name in dirnames:
                path = os.path.join(dirpath, name)
                if os.path.islink(path):
                    files.append(path)

    dirs.sort()
    files.sort(key=file_key)

    for path in itertools.chain(dirs, files):
        print(path, end="\0")


if __name__ == "__main__":
    main()
