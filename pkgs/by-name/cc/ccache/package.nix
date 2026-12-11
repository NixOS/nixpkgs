{
  lib,
  stdenv,
  fetchFromGitHub,
  replaceVars,
  binutils,
  asciidoctor,
  cmake,
  perl,
  fmt,
  hiredis,
  xxhash,
  zstd,
  bashInteractive,
  ctestCheckHook,
  elfutils,
  versionCheckHook,
  writableTmpDirAsHomeHook,
  xcodebuild,
  doctest,
  makeWrapper,
  nix-update-script,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "ccache";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "4.14.3";
=======
<<<<<<< HEAD
  version = "4.14.3";
=======
  version = "4.14.4";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "4.14.4";
=======
  version = "4.14.3";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  src = fetchFromGitHub {
    owner = "ccache";
    repo = "ccache";
    tag = "v${finalAttrs.version}";
    # `git archive` replaces `$Format:%H %D$` in cmake/CcacheVersion.cmake
    # we need to replace it with something reproducible
    # see https://github.com/NixOS/nixpkgs/pull/316524
    postFetch = ''
      sed -i -E \
        's/version_info "([0-9a-f]{40}) .*(tag: v[^,]+).*"/version_info "\1 \2"/g w match' \
        $out/cmake/CcacheVersion.cmake
      if [ -s match ]; then
        rm match
      else # pattern didn't match
        exit 1
      fi
    '';
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-Av+tpeJBnwZqqX4Ag6Kwpnby4mTgMH91+Y4WLLur/Iw=";
=======
<<<<<<< HEAD
    hash = "sha256-Av+tpeJBnwZqqX4Ag6Kwpnby4mTgMH91+Y4WLLur/Iw=";
=======
    hash = "sha256-tfBGCdEFnwT91JgCVpetyXMEZDXkYhEXfequEu+tPC0=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-tfBGCdEFnwT91JgCVpetyXMEZDXkYhEXfequEu+tPC0=";
=======
    hash = "sha256-Av+tpeJBnwZqqX4Ag6Kwpnby4mTgMH91+Y4WLLur/Iw=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  outputs = [
    "out"
    "doc"
    "man"
  ];

  patches = [
    # When building for Darwin, test/run uses dwarfdump, whereas on
    # Linux it uses objdump. We don't have dwarfdump packaged for
    # Darwin, so this patch updates the test to also use objdump on
    # Darwin.
    # Additionally, when cross compiling, the correct target prefix
    # needs to be set.
    (replaceVars ./fix-objdump-path.patch {
      objdump = "${binutils.bintools}/bin/${binutils.targetPrefix}objdump";
    })
  ];

  postPatch = ''
    patchShebangs --build doc/scripts
    patchShebangs --build test/fake-compilers
  '';

  strictDeps = true;

  nativeBuildInputs = [
    asciidoctor
    cmake
    perl
  ];

  buildInputs = [
    fmt
    hiredis
    xxhash
    zstd
  ];

  cmakeFlags = lib.optional (!finalAttrs.finalPackage.doCheck) "-DENABLE_TESTING=OFF";

  doCheck = true;

  nativeCheckInputs = [
    # test/run requires the compgen function which is available in
    # bashInteractive, but not bash.
    bashInteractive
    ctestCheckHook
    versionCheckHook
    writableTmpDirAsHomeHook
  ]
  ++ lib.optional stdenv.hostPlatform.isLinux elfutils # eu-elfcmp
  ++ lib.optional stdenv.hostPlatform.isDarwin xcodebuild;

  checkInputs = [
    doctest
  ];

  # Some tests require running $CC -march=native
  # Test artifacts aren't installed to $out, so this shouldn't affect
  # reproducibility
  preCheck = ''
    export NIX_ENFORCE_NO_NATIVE=0
  ''
  +
    # Darwin wrapper flags trigger warnings, which the test suite
    # treats as errors. Silence these warnings.
    lib.optionalString stdenv.hostPlatform.isDarwin ''
      export NIX_CFLAGS_COMPILE="''${NIX_CFLAGS_COMPILE:-} -Wno-unused-command-line-argument"
    '';

  disabledTests = [
    "test.fileclone" # flaky on hydra, also seems to fail on zfs
    "test.trim_dir" # flaky on hydra (possibly filesystem-specific?)
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [
    "test.basedir"
    "test.multi_arch"
    "test.nocpp2"
  ];

  passthru = {
    # A derivation that provides gcc and g++ commands, but that
    # will end up calling ccache for the given cacheDir
    links =
      { unwrappedCC, extraConfig }:
      stdenv.mkDerivation {
        pname = "ccache-links";
        inherit (finalAttrs) version;
        passthru = {
          isClang = unwrappedCC.isClang or false;
          isGNU = unwrappedCC.isGNU or false;
          isCcache = true;
        }
        // builtins.intersectAttrs {
          hardeningUnsupportedFlagsByTargetPlatform = null;
          hardeningUnsupportedFlags = null;
        } unwrappedCC;
        lib = lib.getLib unwrappedCC;
        nativeBuildInputs = [ makeWrapper ];
        # Unwrapped clang does not have a targetPrefix because it is multi-target
        # target is decided with argv0.
        buildCommand =
          let
            targetPrefix =
              if unwrappedCC.isClang or false then
                ""
              else
                (lib.optionalString (
                  unwrappedCC ? targetConfig && unwrappedCC.targetConfig != null && unwrappedCC.targetConfig != ""
                ) "${unwrappedCC.targetConfig}-");
          in
          ''
            mkdir -p $out/bin

            wrap() {
              local cname="${targetPrefix}$1"
              if [ -x "${unwrappedCC}/bin/$cname" ]; then
                makeWrapper ${finalAttrs.finalPackage}/bin/ccache $out/bin/$cname \
                  --run ${lib.escapeShellArg extraConfig} \
                  --add-flags ${unwrappedCC}/bin/$cname
              fi
            }

            wrap cc
            wrap c++
            wrap gcc
            wrap g++
            wrap clang
            wrap clang++

            for executable in $(ls ${unwrappedCC}/bin); do
              if [ ! -x "$out/bin/$executable" ]; then
                ln -s ${unwrappedCC}/bin/$executable $out/bin/$executable
              fi
            done
            for file in $(ls ${unwrappedCC} | grep -vw bin); do
              ln -s ${unwrappedCC}/$file $out/$file
            done
          '';

        meta = {
          inherit (unwrappedCC.meta) mainProgram;
        };
      };

    updateScript = nix-update-script { };
  };

  meta = {
    description = "Compiler cache for fast recompilation of C/C++ code";
    homepage = "https://ccache.dev";
    downloadPage = "https://ccache.dev/download.html";
    changelog = "https://ccache.dev/releasenotes.html#_ccache_${
      builtins.replaceStrings [ "." ] [ "_" ] finalAttrs.version
    }";
    license = lib.licenses.gpl3Plus;
    maintainers = with lib.maintainers; [
      kira-bruneau
      r-burns
    ];
    platforms = lib.platforms.unix;
    mainProgram = "ccache";
  };
})
