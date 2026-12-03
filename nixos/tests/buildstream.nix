{ pkgs, ... }:
let
  bst = pkgs.buildstream;

  # `bst` is a buildPythonApplication; its own site-packages only contains
  # buildstream's own files, not the propagated runtime deps (protobuf,
  # grpcio, click, ...) that only reach the wrapped `bst` script's PYTHONPATH.
  # `toPythonModule` reinterprets it as a regular library so its full
  # dependency closure gets merged in by `withPackages` below.
  bstModule = pkgs.python3.pkgs.toPythonModule bst;

  # Test fixture plugin package used by test_source_mirror_plugin[pip]; upstream
  # normally installs this via tox before running the pip-origin plugin loading test.
  samplePlugins = pkgs.python3Packages.buildPythonPackage {
    pname = "sample-plugins";
    version = "1.2.3";
    pyproject = true;
    build-system = [ pkgs.python3Packages.setuptools ];
    src = "${bst.src}/tests/plugins/sample-plugins";
    dontCheck = true;
  };
in
{
  name = "buildstream";

  meta.maintainers = with pkgs.lib.maintainers; [ shymega ];

  nodes.machine =
    { pkgs, ... }:
    {
      # The default "auto" diskSize only sizes the root filesystem to fit
      # the system closure, with no scratch space; the suite builds real
      # CAS/cache artifacts under pytest's basetemp (`./tmp`, per
      # setup.cfg) for hundreds of parametrized cases, which exhausts that
      # in a few minutes (`OSError: could not create numbered dir`).
      virtualisation.diskSize = 16 * 1024;
      virtualisation.memorySize = 2048;

      environment.systemPackages = [
        (pkgs.python3.withPackages (
          ps: with ps; [
            bstModule
            pexpect
            pyftpdlib
            pytest
            pytest-datafiles
            pytest-env
            pytest-timeout
            pytest-xdist
            samplePlugins
          ]
        ))
        bst
        pkgs.buildbox
        pkgs.gitMinimal
      ];
    };

  testScript = ''
    machine.succeed("cp -r ${bst.src} /tmp/src && chmod -R u+w /tmp/src")

    # The dummy buildbox-casd scripts spawned by tests/internals/cascache.py use
    # an `/usr/bin/env sh` shebang, which doesn't exist here either.
    machine.succeed(
        "sed -i 's|#!/usr/bin/env sh|#!${pkgs.runtimeShell}|'"
        + " /tmp/src/tests/internals/cascache.py"
    )

    # These two split-share tests (index + storage on separate casd
    # instances) push blob data to the storage server and only the artifact
    # reference to the index server. buildbox 1.4.32 added a new
    # RaInstance::checkBlobs() call from FetchBlob/FetchDirectory
    # (casd/buildboxcasd_rainstance.cpp) that walks every blob/directory an
    # asset reference points to and verifies it's present in the *local*
    # CAS, rejecting the fetch with "Missing N blobs" otherwise; 1.4.31 and
    # earlier had no such check. tests/testutils/artifactshare.py's
    # create_server() never wires the index-only casd to the storage share
    # via `--cas-remote` (it always passes remote_cache_spec=None), so on
    # 1.4.32+ this now-mandatory check can never pass for a split share:
    # the index instance has no way to see blobs that only exist on
    # storage. Confirmed by bisecting buildbox versions (1.4.26/.30/.31
    # pass, 1.4.32 fails) and diffing the two tags' sources.
    machine.succeed(
        "cd /tmp/src && HOME=/root pytest"
        + " --deselect tests/artifactcache/push.py::test_push_split"
        + " --deselect tests/frontend/pull.py::test_pull_missing_blob_split_share"
    )
  '';
}
