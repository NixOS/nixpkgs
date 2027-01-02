{
  version,
  hash,
  patches ? [ ],
  knownVulnerabilities ? [ ],
  extraMeta ? { },
}:

{
  lib,
  stdenv,
  fetchurl,
  which,
  python3,
  gfortran,
  cacert,
  cmake,
  perl,
  gnum4,
  openssl,
  libxml2,
  zlib,
  buildPackages,
  darwin,
  unzip,
  ncurses,
  curl,
  runCommand,
}:

let
  skip_tests = [
    # test flaky on ofborg
    "channels"
    # test flaky
    "read"
    "NetworkOptions"
    "REPL"
    "ccall"
  ]
  ++ lib.optionals (lib.versions.majorMinor version == "1.10") [
    "LinearAlgebra/blas"
    "ambiguous"
    "compiler/contextual"
  ]
  ++ lib.optionals (lib.versionAtLeast version "1.10") [
    # Loading tests try to download package registries in the sandbox.
    "loading"
  ]
  ++ lib.optionals (lib.versionAtLeast version "1.11") [
    "cmdlineargs"
  ]
  ++ lib.optionals (lib.versionAtLeast version "1.12") [
    "Distributed"
    # test flaky because of our RPATH patching
    # https://github.com/NixOS/nixpkgs/pull/230965#issuecomment-1545336489
    "Compiler/codegen"
    "precompile"
    "compileall"
  ]
  ++ lib.optionals (lib.versionOlder version "1.12") [
    "compiler/codegen" # older versions' test was in lowercase
  ];
in

stdenv.mkDerivation (finalAttrs: {
  pname = "julia";

  inherit version patches;

  src = fetchurl {
    url = "https://github.com/JuliaLang/julia/releases/download/v${version}/julia-${version}-full.tar.gz";
    inherit hash;
  };

  strictDeps = true;
  __structuredAttrs = true;

  nativeBuildInputs = [
    which
    python3
    gfortran
    cmake
    perl
    gnum4
    openssl
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [
    curl
    darwin.DarwinTools
    darwin.sigtool
    darwin.autoSignDarwinBinariesHook
    unzip
  ];

  buildInputs = [
    libxml2
    zlib
  ]
  ++ lib.optionals (lib.versionAtLeast version "1.11") [
    cacert
  ];

  dontUseCmakeConfigure = true;

  postPatch = ''
    patchShebangs .
  ''
  +
    # curl's cd2nroff script is invoked with a `#!/usr/bin/env perl` shebang after
    # its source is extracted, so `patchShebangs` can't reach it; fix it up during
    # the extraction step itself.
    ''
      substituteInPlace deps/curl.mk \
        --replace-fail 'jxf $(notdir $<)' \
                       'jxf $(notdir $<) && sed -i "s|/usr/bin/env perl|${lib.getExe buildPackages.perl}|" curl-$(CURL_VER)/scripts/cd2nroff'
    ''
  + lib.optionalString (lib.versionOlder version "1.12") ''
    substituteInPlace deps/tools/common.mk \
      --replace-fail "CMAKE_COMMON := " "CMAKE_COMMON := ${lib.cmakeFeature "CMAKE_POLICY_VERSION_MINIMUM" "3.10"} "
  ''
  + lib.optionalString (lib.versionAtLeast version "1.12") ''
    substituteInPlace deps/openssl.mk \
      --replace-fail 'cd $(dir $<) && $(TAR) -zxf $<' \
                     'cd $(dir $<) && $(TAR) -zxf $< && sed -i "s|/usr/bin/env perl|${lib.getExe buildPackages.perl}|" openssl-$(OPENSSL_VER)/Configure'
  '';

  preBuild = lib.optionalString (lib.versionAtLeast version "1.11") ''
    # terminfo dirs normally inaccessible in build sandbox
    export TERMINFO="${ncurses.out}/share/terminfo/";
  '';

  makeFlags = [
    "prefix=$(out)"
    "USE_BINARYBUILDER=0"
  ]
  ++ lib.optionals stdenv.hostPlatform.isx86_64 [
    # https://github.com/JuliaCI/julia-buildkite/blob/main/utilities/build_envs.sh
    "JULIA_CPU_TARGET=generic;sandybridge,-xsaveopt,clone_all;haswell,-rdrnd,base(1);x86-64-v4,-rdrnd,base(1)"
    # OpenBLAS getarch CPU detection fails in Nix sandbox;
    # Using NEHALEM as a baseline
    "OPENBLAS_TARGET_ARCH=NEHALEM"
    "OPENBLAS_DYNAMIC_ARCH=1"
  ]
  ++ lib.optionals stdenv.hostPlatform.isAarch64 [
    (
      if stdenv.hostPlatform.isDarwin then
        "JULIA_CPU_TARGET=generic;apple-m1,clone_all"
      else
        "JULIA_CPU_TARGET=generic;cortex-a57;thunderx2t99;carmel,clone_all;apple-m1,base(3);neoverse-512tvb,base(3)"
    )
  ];

  postInstall = ''
    rm $out/share/julia/cert.pem
    ln -s ${cacert}/etc/ssl/certs/ca-bundle.crt $out/share/julia/cert.pem
  '';

  # remove forbidden reference to $TMPDIR
  preFixup = lib.optionalString stdenv.hostPlatform.isElf ''
    for file in libcurl.so libgmpxx.so libmpfr.so; do
      patchelf --shrink-rpath --allowed-rpath-prefixes ${builtins.storeDir} "$out/lib/julia/$file"
    done
  '';

  # Code signing is done as part of the build process, but that
  # doesn't quite work so we re-sign it here.
  postFixup = lib.optionalString (stdenv.hostPlatform.isDarwin) ''
    codesign -s - --force --entitlements ./contrib/mac/app/Entitlements.plist $out/bin/julia
  '';

  doInstallCheck = true;

  preInstallCheck = ''
    export HOME=$(mktemp -d)
  '';

  installCheckPhase = ''
    runHook preInstallCheck
    $out/bin/julia --startup-file=no -e '
      using Test, LinearAlgebra, Dates, SHA
      @test 1 + 1 == 2
      @test det([1.0 2.0; 3.0 4.0]) ≈ -2.0
      @test Dates.year(Date(2026, 1, 1)) == 2026
      @test length(sha256("julia")) == 32
    '
    runHook postInstallCheck
  '';

  passthru.tests = {
    testsuite =
      runCommand "julia-${version}-testsuite"
        {
          nativeBuildInputs = [ finalAttrs.finalPackage ];
          # Tests are flaky on aarch64-darwin for unrelated reasons
          meta.platforms = lib.platforms.linux;
        }
        ''
          export JULIA_TEST_USE_MULTIPLE_WORKERS="true"
          if [ -n "''${NIX_BUILD_CORES:-}" ] && [ "$NIX_BUILD_CORES" -gt 0 ]; then
            export JULIA_CPU_THREADS="$NIX_BUILD_CORES"
          fi
          export JULIA_TEST_MAXRSS_MB=2048
          # Some tests require read/write access to $HOME.
          # And $HOME cannot be equal to $TMPDIR as it causes test failures
          export HOME=$(mktemp -d)
          # Some tests (e.g. relocatedepot.jl) and runtests.jl (results_*.json) write
          # into @__DIR__, while Compiler tests look up ../Compiler relative to it.
          testroot=$(mktemp -d)
          ln -s ${finalAttrs.finalPackage}/share/julia/* "$testroot/"
          rm "$testroot/test"
          cp -r ${finalAttrs.finalPackage}/share/julia/test "$testroot/test"
          chmod -R u+w "$testroot/test"
          # Command lifted from `test/Makefile`.
          julia \
            --check-bounds=yes \
            --startup-file=no \
            --depwarn=error \
            "$testroot/test/runtests.jl" \
            --skip internet_required ${toString skip_tests}
          touch $out
        '';
  };

  dontStrip = true;

  enableParallelBuilding = true;

  env = lib.optionalAttrs (lib.versionOlder version "1.11" || stdenv.hostPlatform.isAarch64) {
    NIX_CFLAGS_COMPILE = toString [
      "-Wno-error=implicit-function-declaration"
      "-Wno-error=incompatible-pointer-types"
    ];
  };

  meta = {
    inherit knownVulnerabilities;
    description = "High-level performance-oriented dynamical language for technical computing";
    mainProgram = "julia";
    homepage = "https://julialang.org/";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [
      nickcao
      joshniemela
      thomasjm
      taranarmo
    ];
    platforms = [
      "x86_64-linux"
      "aarch64-linux"
      "aarch64-darwin"
    ];
  }
  // extraMeta;
})
