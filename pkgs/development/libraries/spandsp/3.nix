{
  fetchFromGitHub,
  callPackage,
  libjpeg,
}:

((callPackage ./common.nix { }) {
  version = "3.1.1";
  src = fetchFromGitHub {
    owner = "freeswitch";
    repo = "spandsp";
    tag = "v3.1.1";
    hash = "sha256-RTJNWuKAXAxRnMp14t9TXQombXqwvSplstBJ+OlzA9w=";
  };

  patches = [
    # https://github.com/freeswitch/spandsp/pull/120
    ./Fix-buffer-overrun-in-t85-tests.patch

    # https://github.com/freeswitch/spandsp/pull/116
    ./fix-bit-operations-ub-3.1.patch
  ];
}).overrideAttrs
  (
    finalAttrs: previousAttrs: {
      propagatedBuildInputs = previousAttrs.propagatedBuildInputs or [ ] ++ [
        libjpeg
      ];

      # 3.1 added a Darwin branch to autogen.sh that requires Homebrew's
      # glibtoolize; the libtool package provides it as libtoolize
      postPatch = previousAttrs.postPatch + ''
        substituteInPlace autogen.sh \
          --replace-fail 'version_compare glibtoolize' 'version_compare libtoolize'
      '';

      disabledTests = previousAttrs.disabledTests ++ [
        # Need /dev/spandsp, like pseudo_terminal_tests
        "sprt_tests"
        "v150_1_tests"
      ];
    }
  )
