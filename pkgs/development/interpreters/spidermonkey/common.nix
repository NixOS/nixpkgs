{ version, hash }:

{
  callPackage,
  lib,
  stdenv,
  fetchurl,
  fetchpatch,

  # build time
  apple-sdk_15,
  buildPackages,
  cargo,
  m4,
  perl,
  pkg-config,
  python313,
  rust-cbindgen,
  rustPlatform,
  rustc,
  which,
  zip,

  # runtime
  icu77,
  nspr,
  readline,
  zlib,
  libiconv,

  # tests
  testers,
}:

let
  apple-sdk = apple-sdk_15;
in
stdenv.mkDerivation (finalAttrs: {
  pname = "spidermonkey";
  inherit version;

  outputs = [
    "out"
    "dev"
  ];

  src = fetchurl {
    url = "mirror://mozilla/firefox/releases/${finalAttrs.version}esr/source/firefox-${finalAttrs.version}esr.source.tar.xz";
    inherit hash;
  };

  patches = [
    # use pkg-config for all systems
    ./always-check-for-pkg-config-128.patch
    ./allow-system-s-nspr-and-icu-on-bootstrapped-sysroot-128.patch
    # mozjs-140.pc does not contain -DXP_UNIX on Linux
    # https://bugzilla.mozilla.org/show_bug.cgi?id=1973994
    (fetchpatch {
      url = "https://src.fedoraproject.org/rpms/mozjs140/raw/49492baa47bc1d7b7d5bc738c4c81b4661302f27/f/9aa8b4b051dd539e0fbd5e08040870b3c712a846.patch";
      hash = "sha256-SsyO5g7wlrxE7y2+VTHfmUDamofeZVqge8fv2y0ZhuU=";
    })

    # fixes GCC -> rustc translation of ppc64 triplets that specify ELF ABI version
    # https://bugzilla.mozilla.org/show_bug.cgi?id=2093443
    ./ppc64-explicit-elf-abi-support.patch
  ]
  ++ lib.optionals (stdenv.hostPlatform.system == "i686-linux") [
    # Fixes i686 build, https://bugzilla.mozilla.org/show_bug.cgi?id=1729459
    ./fix-float-i686.patch
  ]
  ++ lib.optionals stdenv.hostPlatform.is32bit [
    ./fix-32bit-build.patch
  ];

  nativeBuildInputs = [
    cargo
    m4
    perl
    pkg-config
    python313
    rustc
    rustc.llvmPackages.llvm # for llvm-objdump
    which
    zip
    rust-cbindgen
    rustPlatform.bindgenHook
  ];

  buildInputs = [
    icu77
    nspr
    readline
    zlib
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [
    libiconv
    apple-sdk
  ];

  depsBuildBuild = [
    buildPackages.stdenv.cc
  ];

  strictDeps = true;

  setOutputFlags = false; # Configure script only understands --includedir

  configureFlags = [
    "--with-intl-api"
    "--with-system-icu"
    "--with-system-nspr"
    "--with-system-zlib"
    # Fedora and Arch disable optimize, but it doesn't seme to be necessary
    # It turns on -O3 which some gcc version had a problem with:
    # https://src.fedoraproject.org/rpms/mozjs38/c/761399aba092bcb1299bb4fccfd60f370ab4216e
    "--enable-optimize"
    "--enable-readline"
    "--enable-release"
    "--enable-shared-js"
    "--disable-debug"
    # For pkgconfig file.
    # https://bugzilla.mozilla.org/show_bug.cgi?id=1907030
    # https://bugzilla.mozilla.org/show_bug.cgi?id=1957023
    "--includedir=${placeholder "dev"}/include"
  ]
  ++ lib.optionals (stdenv.hostPlatform.isDarwin) [
    "--with-macos-sdk=${apple-sdk.sdkroot}"
  ]
  ++ [
    "--disable-jemalloc"
    "--disable-strip"
    "--disable-tests"
    # Spidermonkey seems to use different host/build terminology for cross
    # compilation here.
    "--host=${stdenv.buildPlatform.config}"
    "--target=${stdenv.hostPlatform.config}"
  ];

  # mkDerivation by default appends --build/--host to configureFlags when cross compiling
  # These defaults are bogus for Spidermonkey - avoid passing them by providing an empty list
  configurePlatforms = [ ];

  enableParallelBuilding = true;

  preConfigure =
    lib.optionalString stdenv.hostPlatform.isRiscV64 ''
      # match the vendor too, so rustc picks riscv64gc over riscv64-oe-linux-gnu
      substituteInPlace build/moz.configure/rust.configure \
        --replace-fail \
          'and c.target.raw_cpu == host_or_target.raw_cpu' \
          'and c.target.raw_cpu == host_or_target.raw_cpu and c.target.vendor == host_or_target.vendor'
    ''
    + ''
      export MOZBUILD_STATE_PATH=$TMPDIR/mozbuild
      export LIBXUL_DIST=$out
      export PYTHON="${buildPackages.python3.interpreter}"
      export M4=m4
      export AWK=awk
      export AS=$CC
      export AC_MACRODIR=$PWD/build/autoconf/
      patchShebangs build/cargo-linker
      # We can't build in js/src/, so create a build dir
      mkdir obj
      cd obj/
      configureScript=../js/src/configure
    '';

  # '-Wformat-security' ignored without '-Wformat'
  env.NIX_CFLAGS_COMPILE = "-Wformat";

  # Remove unnecessary static lib
  preFixup = ''
    moveToOutput bin/js${lib.versions.major finalAttrs.version}-config "$dev"
    rm $out/lib/libjs_static.ajs
    ln -s $out/bin/js${lib.versions.major finalAttrs.version} $out/bin/js
  '';

  passthru = {
    tests = {
      run = callPackage ./test.nix {
        spidermonkey = finalAttrs.finalPackage;
      };
      pkg-config = testers.hasPkgConfigModules {
        package = finalAttrs.finalPackage;
      };
    };
    updateScript = lib.getExe (
      callPackage ./update.nix { version = lib.versions.major finalAttrs.version; }
    );
  };

  __structuredAttrs = true;

  meta = {
    changelog = "https://www.firefox.com/en-US/firefox/${finalAttrs.version}/releasenotes/";
    description = "Mozilla's JavaScript engine written in C/C++";
    homepage = "https://spidermonkey.dev/";
    license = lib.licenses.mpl20;
    maintainers = with lib.maintainers; [
      bobby285271
    ];
    platforms = lib.platforms.unix;
    pkgConfigModules = [
      "mozjs-${lib.versions.major finalAttrs.version}"
    ];
  };
})
