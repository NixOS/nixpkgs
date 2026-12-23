catch_conflicts.py
==================

The file `catch_conflicts.py` is in a subdirectory because, if it isn't, the `/nix/store/` directory is added to `sys.path`, causing a delay when building.

Pointers:

- [Python documentation for `sys.path`](https://docs.python.org/3/library/sys.html#sys.path)

- [Nixpkgs PR #23600: "Move catch_conflicts.py into subdirectory"](https://github.com/NixOS/nixpkgs/pull/23600)
