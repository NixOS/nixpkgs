{
  lib,
  stdenv,
  icu,
  zlib,
  bzip2,
  zstd,
  xz,
  python ? null,
  fixDarwinDylibNames,
  libiconv,
  libxcrypt,
  makePkgconfigItem,
  copyPkgconfigItems,
  boost-build,
  fetchpatch,
  which,
  toolset ?
    if stdenv.cc.isClang then
      "clang"
    else if stdenv.cc.isGNU then
      "gcc"
    else
      null,
  enableRelease ? true,
  enableDebug ? false,
  enableSingleThreaded ? false,
  enableMultiThreaded ? true,
  enableShared ? !(with stdenv.hostPlatform; isStatic || isMinGW), # problems for now
  enableStatic ? !enableShared,
  enablePython ? false,
  enableNumpy ? false,
  enableIcu ? stdenv.hostPlatform == stdenv.buildPlatform,
  taggedLayout ? (
    (enableRelease && enableDebug)
    || (enableSingleThreaded && enableMultiThreaded)
    || (enableShared && enableStatic)
  ),
  patches ? [ ],
  boostBuildPatches ? [ ],
  useMpi ? false,
  mpi,
  extraB2Args ? [ ],

  # Attributes inherit from specific versions
  version,
  src,
  ...
}:

# We must build at least one type of libraries
assert enableShared || enableStatic;

assert enableNumpy -> enablePython;

let

  variant = lib.concatStringsSep "," (
    lib.optional enableRelease "release" ++ lib.optional enableDebug "debug"
  );

  threading = lib.concatStringsSep "," (
    lib.optional enableSingleThreaded "single" ++ lib.optional enableMultiThreaded "multi"
  );

  link = lib.concatStringsSep "," (
    lib.optional enableShared "shared" ++ lib.optional enableStatic "static"
  );

  runtime-link = if enableShared then "shared" else "static";

  # To avoid library name collisions
  layout = if taggedLayout then "tagged" else "system";

  needUserConfig =
    stdenv.hostPlatform != stdenv.buildPlatform
    || enablePython
    || useMpi
    || (stdenv.hostPlatform.isDarwin && enableShared);

  b2Args = lib.concatStringsSep " " (
    [
      "--includedir=$dev/include"
      "--libdir=$out/lib"
      "-j$NIX_BUILD_CORES"
      "--layout=${layout}"
      "variant=${variant}"
      "threading=${threading}"
      "link=${link}"
    ]
    ++ lib.optionals (lib.versionAtLeast version "1.85") [
      (
        # The stacktrace from exception feature causes memory leaks when built
        # with libc++. For all other standard library implementations, i.e.
        # libstdc++, we must acknowledge this or stacktrace refuses to compile.
        # Issue upstream: https://github.com/boostorg/stacktrace/issues/163
        if (stdenv.cc.libcxx != null) then
          "boost.stacktrace.from_exception=off"
        else
          "define=BOOST_STACKTRACE_LIBCXX_RUNTIME_MAY_CAUSE_MEMORY_LEAK"
      )
    ]
    # TODO: make this unconditional
    ++
      lib.optionals
        (
          stdenv.hostPlatform != stdenv.buildPlatform
          ||
            # required on mips; see 61d9f201baeef4c4bb91ad8a8f5f89b747e0dfe4
            (stdenv.hostPlatform.isMips && lib.versionAtLeast version "1.79")
        )
        [
          "address-model=${toString stdenv.hostPlatform.parsed.cpu.bits}"
          "architecture=${
            if stdenv.hostPlatform.isMips64 then
              if lib.versionOlder version "1.78" then "mips1" else "mips"
            else if stdenv.hostPlatform.isS390 then
              "s390x"
            else
              toString stdenv.hostPlatform.parsed.cpu.family
          }"
          # env in host triplet for Mach-O is "macho", but boost binary format for Mach-O is "mach-o"
          "binary-format=${
            if stdenv.hostPlatform.isMacho then
              "mach-o"
            else
              toString stdenv.hostPlatform.parsed.kernel.execFormat.name
          }"
          "target-os=${
            if stdenv.hostPlatform.isCygwin then "cygwin" else toString stdenv.hostPlatform.parsed.kernel.name
          }"

          # adapted from table in boost manual
          # https://www.boost.org/doc/libs/1_66_0/libs/context/doc/html/context/architectures.html
          "abi=${
            if stdenv.hostPlatform.parsed.cpu.family == "arm" then
              "aapcs"
            else if (stdenv.hostPlatform.isWindows || stdenv.hostPlatform.isCygwin) then
              "ms"
            else if stdenv.hostPlatform.isMips32 then
              "o32"
            else if stdenv.hostPlatform.isMips64n64 then
              "n64"
            else
              "sysv"
          }"
        ]
    ++ lib.optional (link != "static") "runtime-link=${runtime-link}"
    ++ lib.optional (variant == "release") "debug-symbols=off"
    ++ lib.optional (toolset != null) "toolset=${toolset}"
    ++ lib.optional (!enablePython) "--without-python"
    ++ lib.optional needUserConfig "--user-config=user-config.jam"
    ++ lib.optional (stdenv.buildPlatform.isDarwin && stdenv.hostPlatform.isLinux) "pch=off"
    ++ lib.optionals stdenv.hostPlatform.isMinGW [
      "threadapi=win32"
    ]
    ++ extraB2Args
  );

in

stdenv.mkDerivation {
  pname = "boost";

  inherit src version;

  patchFlags = [ ];

  patches =
    patches
    ++ lib.optional (
      lib.versionOlder version "1.88" && stdenv.hostPlatform.isDarwin
    ) ./darwin-no-system-python.patch
    ++ lib.optionals (lib.versionOlder version "1.88") [
      ./cmake-paths-173.patch
      # A typo in a template fails with clang >= 19 and gcc >= 15
      (fetchpatch {
        url = "https://github.com/boostorg/thread/commit/49ccf9c30a0ca556873dbf64b12b0d741d1b3e66.patch";
        relative = "include";
        sha256 = "sha256-O1dH8H1kPZvj4ol47TvlW7+MIejy7uggcIOnZ2t8/UI=";
      })
    ]
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
<<<<<<< HEAD
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

    ++ lib.optional (lib.versionAtLeast version "1.88") ./cmake-paths-188.patch
    ++ lib.optional (version == "1.77.0") (fetchpatch {
      url = "https://github.com/boostorg/math/commit/7d482f6ebc356e6ec455ccb5f51a23971bf6ce5b.patch";
      relative = "include";
      sha256 = "sha256-KlmIbixcds6GyKYt1fx5BxDIrU7msrgDdYo9Va/KJR4=";
    })
<<<<<<< HEAD
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
    # Fix musl builds.
    ++ lib.optional (version == "1.93.0") (fetchpatch {
      url = "https://github.com/boostorg/serialization/commit/3e4f164ed226215bf2772a4f04a621a516d7978c.patch";
      relative = "include";
      hash = "sha256-p9Zn8If+ZmWqS1FyaRSv8NaclRZtcq3f9QWAYbWuqww=";
    })
    ++ lib.optional (lib.versionAtLeast version "1.88") ./cmake-paths-188.patch
<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======

    ++ lib.optional (lib.versionAtLeast version "1.88") ./cmake-paths-188.patch
    ++ lib.optional (version == "1.77.0") (fetchpatch {
      url = "https://github.com/boostorg/math/commit/7d482f6ebc356e6ec455ccb5f51a23971bf6ce5b.patch";
      relative = "include";
      sha256 = "sha256-KlmIbixcds6GyKYt1fx5BxDIrU7msrgDdYo9Va/KJR4=";
    })
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    # Fixes ABI detection
    ++ lib.optional (version == "1.83.0") (fetchpatch {
      url = "https://github.com/boostorg/context/commit/6fa6d5c50d120e69b2d8a1c0d2256ee933e94b3b.patch";
      stripLen = 1;
      extraPrefix = "libs/context/";
      sha256 = "sha256-bCfLL7bD1Rn4Ie/P3X+nIcgTkbXdCX6FW7B9lHsmVW8=";
    })
    # Backports https://github.com/boostorg/context/pull/331, which prevents
    # an optimisation that breaks coroutine migration between threads.
    # (mostly needed to avoid conflicts when applying the patch below,
    # but it's a meaningful standalone fix too).
    ++
      lib.optional (lib.versionAtLeast version "1.88.0" && lib.versionOlder version "1.92.0")
        (fetchpatch {
          url = "https://github.com/boostorg/context/commit/0921b9fd5c776aec7748475c6c10807e0d51bc6d.patch";
          relative = "include";
          hash = "sha256-nQYMd3HFsDLxijnGdyas0ZHs3ylQVMGQL14K7F6MkF0=";
        })
    # Backports https://github.com/boostorg/context/pull/337 which fixes a regression that breaks
    # std::uncaught_exceptions for abandoned coroutines under libstdc++ and fcontext implementation.
    # This bug also caused subtle breakage in Nix. See https://github.com/NixOS/nix/issues/16174.
    # The fix was merged upstream in time for 1.92.0.
    ++
      lib.optional (lib.versionAtLeast version "1.88.0" && lib.versionOlder version "1.92.0")
        (fetchpatch {
          url = "https://github.com/boostorg/context/commit/5883212311535a0046031d74d1568ae173c1e35b.patch";
          relative = "include";
          hash = "sha256-CytNLi2d0wjI/lY5lDv98mwwQaEt7qeIs4UkE6QgCBU=";
        })
    ++
      # This also broke Nix https://github.com/NixOS/nix/issues/13145 and probably much more dependants too.
      lib.optional (lib.versionAtLeast version "1.88.0" && lib.versionOlder version "1.89.0")
        (fetchpatch {
          url = "https://github.com/boostorg/context/commit/c79564d0de69422ed33f2fbc892908ad510e6a19.patch";
          relative = "include";
          hash = "sha256-5iZ+rSdtyOupBUYws6U8whd43XMkTlQlApW5xvE0ZB4=";
        })
    # This fixes another issue regarding ill-formed constant expressions, which is a default error
    # in clang 16 and will be a hard error in clang 17.
    ++ lib.optional (lib.versionOlder version "1.80") (fetchpatch {
      url = "https://github.com/boostorg/log/commit/77f1e20bd69c2e7a9e25e6a9818ae6105f7d070c.patch";
      relative = "include";
      hash = "sha256-6qOiGJASm33XzwoxVZfKJd7sTlQ5yd+MMFQzegXm5RI=";
    })
    ++ lib.optionals (lib.versionOlder version "1.81") [
      # libc++ 15 dropped support for `std::unary_function` and `std::binary_function` in C++17+.
      # C++17 is the default for clang 16, but clang 15 is also affected in that language mode.
      # This patch is for Boost 1.80, but it also applies to earlier versions.
      (fetchpatch {
        url = "https://www.boost.org/patches/1_80_0/0005-config-libcpp15.patch";
        hash = "sha256-ULFMzKphv70unvPZ3o4vSP/01/xbSM9a2TlIV67eXDQ=";
      })
      # This fixes another ill-formed constant expressions issue flagged by clang 16.
      (fetchpatch {
        url = "https://github.com/boostorg/numeric_conversion/commit/50a1eae942effb0a9b90724323ef8f2a67e7984a.patch";
        relative = "include";
        hash = "sha256-dq4SVgxkPJSC7Fvr59VGnXkM4Lb09kYDaBksCHo9C0s=";
      })
      # This fixes an issue in Python 3.11 about Py_TPFLAGS_HAVE_GC
      (fetchpatch {
        name = "python311-compatibility.patch";
        url = "https://github.com/boostorg/python/commit/a218babc8daee904a83f550fb66e5cb3f1cb3013.patch";
        hash = "sha256-IHxLtJBx0xSy7QEr8FbCPofsjcPuSYzgtPwDlx1JM+4=";
        stripLen = 1;
        extraPrefix = "libs/python/";
      })
    ]

    ++ lib.optional (
      lib.versionAtLeast version "1.81" && lib.versionOlder version "1.88" && stdenv.cc.isClang
    ) ./fix-clang-target.patch
    ++
      lib.optional (lib.versionAtLeast version "1.86" && lib.versionOlder version "1.87")
        # Backport fix for NumPy 2 support.
        (
          fetchpatch {
            name = "boost-numpy-2-compatibility.patch";
            url = "https://github.com/boostorg/python/commit/0474de0f6cc9c6e7230aeb7164af2f7e4ccf74bf.patch";
            stripLen = 1;
            extraPrefix = "libs/python/";
            hash = "sha256-0IHK55JSujYcwEVOuLkwOa/iPEkdAKQlwVWR42p/X2U=";
          }
        )
    ++
      lib.optional
        (
          lib.versionAtLeast version "1.91"
          && lib.versionOlder version "1.92"
          && stdenv.hostPlatform.isLoongArch64
        )
        # Fix crash in var_defines when define string is empty
        # https://github.com/boostorg/boost/issues/1141
        (
          fetchpatch {
            url = "https://github.com/boostorg/build/commit/708353cdeb6006757e7c6971283efb53f718ae25.patch";
            stripLen = 1;
            extraPrefix = "tools/build/";
            hash = "sha256-uFdxuL3DXvr/jmz7jv/q76/S8JaNF//2ogTMwG/D2nY=";
          }
        )
    ++ lib.optionals (version == "1.87.0") [
      # Fix operator<< for shared_ptr and intrusive_ptr
      # https://github.com/boostorg/smart_ptr/issues/115
      (fetchpatch {
        url = "https://github.com/boostorg/smart_ptr/commit/e7433ba54596da97cb7859455cd37ca140305a9c.patch";
        relative = "include";
        hash = "sha256-9JvKQOAB19wQpWLNAhuB9eL8qKqXWTQHAJIXdLYMNG8=";
      })
      # Fixes ABI detection on some platforms (like loongarch64)
      (fetchpatch {
        url = "https://github.com/boostorg/context/commit/63996e427b4470c7b99b0f4cafb94839ea3670b6.patch";
        stripLen = 1;
        extraPrefix = "libs/context/";
        hash = "sha256-Z8uw2+4IEybqVcU25i/0XJKS16hi/+3MXUxs53ghjL0=";
      })
    ]
    ++ lib.optional (
      stdenv.hostPlatform.isCygwin && lib.versionAtLeast version "1.87" && lib.versionOlder version "1.88"
    ) ./Fix-cygwin-build-187.patch
    ++ lib.optional (
      stdenv.hostPlatform.isCygwin && lib.versionAtLeast version "1.89" && lib.versionOlder version "1.90"
    ) ./Fix-cygwin-build-189.patch;

  meta = {
    homepage = "http://boost.org/";
    description = "Collection of C++ libraries";
    license = lib.licenses.boost;
    platforms = lib.platforms.unix ++ lib.platforms.windows;
    # boost-context lacks support for the N32 ABI on mips64.  The build
    # will succeed, but packages depending on boost-context will fail with
    # a very cryptic error message.
    badPlatforms = [ lib.systems.inspect.patterns.isMips64n32 ];
    broken =
      enableNumpy && lib.versionOlder version "1.86" && lib.versionAtLeast python.pkgs.numpy.version "2";
  };

  passthru = {
    inherit boostBuildPatches;
  };

  preConfigure =
    lib.optionalString useMpi ''
      cat << EOF >> user-config.jam
      using mpi : ${lib.getDev mpi}/bin/mpiCC ;
      EOF
    ''
    # On darwin we need to add the `$out/lib` to the libraries' rpath explicitly,
    # otherwise the dynamic linker is unable to resolve the reference to @rpath
    # when the boost libraries want to load each other at runtime.
    + lib.optionalString (stdenv.hostPlatform.isDarwin && enableShared) ''
      cat << EOF >> user-config.jam
      using clang-darwin : : ${stdenv.cc.targetPrefix}c++
        : <linkflags>"-rpath $out/lib/"
          <archiver>$AR
          <ranlib>$RANLIB
        ;
      EOF
    ''
    # b2 has trouble finding the correct compiler and tools for cross compilation
    # since it apparently ignores $CC, $AR etc. Thus we need to set everything
    # in user-config.jam. To keep things simple we just set everything in an
    # uniform way for clang and gcc (which works thanks to our cc-wrapper).
    # We pass toolset later which will make b2 invoke everything in the right
    # way -- the other toolset in user-config.jam will be ignored.
    + lib.optionalString (stdenv.hostPlatform != stdenv.buildPlatform) ''
      cat << EOF >> user-config.jam
      using gcc : cross : ${stdenv.cc.targetPrefix}c++
        : <archiver>$AR
          <ranlib>$RANLIB
        ;

      using clang : cross : ${stdenv.cc.targetPrefix}c++
        : <archiver>$AR
          <ranlib>$RANLIB
        ;
      EOF
    ''
    # b2 needs to be explicitly told how to find Python when cross-compiling
    + lib.optionalString enablePython ''
      cat << EOF >> user-config.jam
      using python : : ${python.pythonOnBuildForHost.interpreter}
        : ${python}/include/${python.libPrefix}
        : ${python}/lib
        ;
      EOF
    '';

  # Fix compilation to 32-bit ARM with clang in downstream packages
  # https://github.com/ned14/outcome/pull/308
  # https://github.com/boostorg/json/pull/1064
  postPatch = lib.optionalString (version == "1.87.0") ''
    substituteInPlace \
      boost/outcome/outcome_gdb.h \
      boost/outcome/experimental/status-code/status_code.hpp \
      boost/json/detail/gdb_printers.hpp \
      boost/unordered/unordered_printers.hpp \
      boost/interprocess/interprocess_printers.hpp \
      libs/json/pretty_printers/generate-gdb-header.py \
      --replace-fail ",@progbits,1" ",%progbits,1"
  '';

  env = {
    NIX_CFLAGS_LINK = lib.optionalString stdenv.hostPlatform.isDarwin "-headerpad_max_install_names";
    # copyPkgconfigItems will substitute these in the pkg-config file
    includedir = "${placeholder "dev"}/include";
    libdir = "${placeholder "out"}/lib";
  };

  pkgconfigItems = [
    (makePkgconfigItem {
      name = "boost";
      inherit version;
      # Exclude other variables not needed by meson
      variables = {
        includedir = "@includedir@";
        libdir = "@libdir@";
      };
    })
  ];

  enableParallelBuilding = true;

  nativeBuildInputs = [
    which
    boost-build
    copyPkgconfigItems
  ]
  ++ lib.optional stdenv.hostPlatform.isDarwin fixDarwinDylibNames;
  buildInputs = [
    zlib
    bzip2
    libiconv
  ]
  ++ lib.optional (lib.versionAtLeast version "1.69") zstd
  ++ [ xz ]
  ++ lib.optional enableIcu icu
  ++ lib.optionals enablePython [
    libxcrypt
    python
  ]
  ++ lib.optional enableNumpy python.pkgs.numpy;

  configureScript = "./bootstrap.sh";
  configurePlatforms = [ ];
  dontDisableStatic = true;
  dontAddStaticConfigureFlags = true;
  configureFlags = [
    "--includedir=$(dev)/include"
    "--libdir=$(out)/lib"
    "--with-bjam=b2" # prevent bootstrapping b2 in configurePhase
  ]
  ++ lib.optional (toolset != null) "--with-toolset=${toolset}"
  ++ [ (if enableIcu then "--with-icu=${icu.dev}" else "--without-icu") ];

  buildPhase = ''
    runHook preBuild
    b2 ${b2Args}
    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall

    # boostbook is needed by some applications
    mkdir -p $dev/share/boostbook
    cp -a tools/boostbook/{xsl,dtd} $dev/share/boostbook/

    # Let boost install everything else
    b2 ${b2Args} install

    runHook postInstall
  '';

  postFixup = lib.optionalString stdenv.hostPlatform.isMinGW ''
    $RANLIB "$out/lib/"*.a
  '';

  outputs = [
    "out"
    "dev"
  ];
  setOutputFlags = false;

  strictDeps = true;

  __structuredAttrs = true;
}
