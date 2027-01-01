# Bazelisk {#module-programs-bazelisk}

The `programs.bazelisk` module installs Bazelisk as both {command}`bazelisk`
and {command}`bazel`, enables {option}`programs.nix-ld.enable` and
{option}`services.envfs.enable` so unpatched upstream Bazel binaries can run
and resolve `/bin/bash`, and writes {file}`/etc/bazel.bazelrc` with Nix store
paths for common action and test tools.

Set {option}`programs.bazelisk.cc` and {option}`programs.bazelisk.cxx` when a
project needs C or C++ toolchain detection through `rules_cc`. Project-specific
flags still belong in {file}`.bazelrc.user`.
