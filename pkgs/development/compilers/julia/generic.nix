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
  libgit2,
  libssh2,
  libxml2,
  nghttp2,
  zlib,
  zstd,
  buildPackages,
  darwin,
  unzip,
  ncurses,
  curl,
}:

let
  # Julia >= 1.12 swapped its vendored TLS stack from mbedtls to OpenSSL and
  # supports the USE_SYSTEM_* build flags to link against system libraries.
  # Sonames checked against Julia's stdlib JLL stubs (stdlib/*_jll):
  #   libssl.so.3, libcrypto.so.3, libcurl.so.4, libgit2.so.1.9,
  #   libssh2.so.1, libnghttp2.so.14, libz.so.1, libzstd.so.1
  # libgit2 encodes MAJOR.MINOR in its soname (e.g. libgit2.so.1.9), so
  # postPatch updates stdlib/LibGit2_jll/src/LibGit2_jll.jl to match nixpkgs'
  # lib.versions.majorMinor libgit2.version, and postInstallCheck runs an
  # offline LibGit2 functional smoke test to catch ABI incompatibilities.
  useSystemNetworkStack = lib.versionAtLeast version "1.12";
  useSystemZstd = useSystemNetworkStack && lib.versionAtLeast version "1.13";

  coreNetworkLibs = [
    openssl
    curl
    libgit2
    libssh2
    nghttp2
  ];

  compressionLibs = [
    zlib
  ]
  ++ lib.optionals useSystemZstd [
    zstd
  ];

  networkStackLibs = coreNetworkLibs ++ compressionLibs;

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
  ]
  ++ lib.optionals useSystemNetworkStack [
    # Upstream stdlib JLL stub tests assert exact equality with BinaryBuilder's
    # pinned versions (e.g. OpenSSL 3.5.8, Zstd 1.5.7). When devendored, system
    # versions differ. Functional testing is covered by the offline stdlib
    # suites (LibCURL_jll, Tar, Sockets, etc.) and postInstallCheck smoke tests.
    "OpenSSL_jll"
    "LibGit2_jll"
    "LibSSH2_jll"
    "nghttp2_jll"
    "Zlib_jll"
  ]
  ++ lib.optionals useSystemZstd [
    "Zstd_jll"
  ];
in

stdenv.mkDerivation (
  {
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
    ++ lib.optionals useSystemZstd [
      # base/Makefile symlinks the zstd CLI into libexec/julia for Pkg to use
      # (assumes buildPlatform == hostPlatform, as Julia requires for sysimage generation)
      zstd.bin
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
    ]
    ++ lib.optionals useSystemNetworkStack coreNetworkLibs
    ++ lib.optionals useSystemZstd [
      zstd
    ];

    dontUseCmakeConfigure = true;

    postPatch = ''
      patchShebangs .
    ''
    +
      lib.optionalString (!useSystemNetworkStack)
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
    + lib.optionalString useSystemNetworkStack ''
      # libgit2 encodes MAJOR.MINOR in its soname (e.g. libgit2.so.1.9), while
      # upstream LibGit2_jll hardcodes its BinaryBuilder minor version. Match
      # nixpkgs' libgit2 version dynamically; ABI compatibility is verified by
      # the offline LibGit2 smoke test in postInstallCheck.
      grep -Eq '"@rpath/libgit2\.[0-9]+\.[0-9]+\.dylib"' stdlib/LibGit2_jll/src/LibGit2_jll.jl
      grep -Eq '"libgit2\.so\.[0-9]+\.[0-9]+"' stdlib/LibGit2_jll/src/LibGit2_jll.jl
      sed -i -E \
        -e 's|"@rpath/libgit2\.[0-9]+\.[0-9]+\.dylib"|"@rpath/libgit2.${lib.versions.majorMinor libgit2.version}.dylib"|' \
        -e 's|"libgit2\.so\.[0-9]+\.[0-9]+"|"libgit2.so.${lib.versions.majorMinor libgit2.version}"|' \
        stdlib/LibGit2_jll/src/LibGit2_jll.jl
    '';

    preBuild = lib.optionalString (lib.versionAtLeast version "1.11") ''
      # terminfo dirs normally inaccessible in build sandbox
      export TERMINFO="${ncurses.out}/share/terminfo/";
    '';

    env =
      (lib.optionalAttrs (lib.versionOlder version "1.11" || stdenv.hostPlatform.isAarch64) {
        NIX_CFLAGS_COMPILE = toString [
          "-Wno-error=implicit-function-declaration"
          "-Wno-error=incompatible-pointer-types"
        ];
      })
      // (lib.optionalAttrs useSystemNetworkStack (
        # `base/Makefile` locates system libraries with Julia's `libwhich`
        # helper, which resolves them via a bare dlopen(). Point the dynamic
        # loader at `networkStackLibs` during the build.
        if stdenv.hostPlatform.isDarwin then
          { DYLD_FALLBACK_LIBRARY_PATH = lib.makeLibraryPath networkStackLibs; }
        else
          { LD_LIBRARY_PATH = lib.makeLibraryPath networkStackLibs; }
      ));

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
      "JULIA_CPU_TARGET=generic;cortex-a57;thunderx2t99;carmel,clone_all;apple-m1,base(3);neoverse-512tvb,base(3)"
    ]
    ++ lib.optionals useSystemNetworkStack [
      "USE_SYSTEM_OPENSSL=1"
      "USE_SYSTEM_LIBSSH2=1"
      "USE_SYSTEM_NGHTTP2=1"
      "USE_SYSTEM_CURL=1"
      "USE_SYSTEM_LIBGIT2=1"
      "USE_SYSTEM_ZLIB=1"
    ]
    ++ lib.optionals useSystemZstd [
      "USE_SYSTEM_ZSTD=1"
    ];

    postInstall =
      if useSystemNetworkStack then
        ''
          ln -sf ${cacert}/etc/ssl/certs/ca-bundle.crt $out/share/julia/cert.pem
        ''
      else
        ''
          rm $out/share/julia/cert.pem
          ln -s ${cacert}/etc/ssl/certs/ca-bundle.crt $out/share/julia/cert.pem
        '';

    # remove forbidden reference to $TMPDIR
    preFixup =
      lib.optionalString useSystemNetworkStack ''
        # Set in env for the build only; unset before fixupPhase so host tools
        # and fixup hooks run with a clean dynamic linker environment.
        unset ${if stdenv.hostPlatform.isDarwin then "DYLD_FALLBACK_LIBRARY_PATH" else "LD_LIBRARY_PATH"}
      ''
      + lib.optionalString stdenv.hostPlatform.isElf ''
        for file in ${lib.optionalString (!useSystemNetworkStack) "libcurl.so "}libgmpxx.so libmpfr.so; do
          patchelf --shrink-rpath --allowed-rpath-prefixes ${builtins.storeDir} "$out/lib/julia/$file"
        done
      '';

    # Code signing is done as part of the build process, but that
    # doesn't quite work so we re-sign it here.
    postFixup =
      lib.optionalString stdenv.hostPlatform.isDarwin ''
        codesign -s - --force --entitlements ./contrib/mac/app/Entitlements.plist $out/bin/julia
      ''
      + lib.optionalString useSystemNetworkStack ''
        # Julia's installer symlinks most system libraries into lib/julia under
        # their unversioned names (libssl.so etc.), and zlib and zstd not at all,
        # but the stdlib JLL stubs dlopen their exact sonames (libssl.so.3 etc.),
        # which can only be resolved through the library search path of the
        # caller (libjulia-internal). On ELF, libjulia-codegen, libLLVM, and lld
        # also depend directly on system zlib (and zstd on 1.13+), but Julia's
        # installer resets their RUNPATH to point only to lib/julia. Because
        # patchelf --shrink-rpath in the fixup phase would drop non-NEEDED
        # rpaths, add them here in postFixup.
        ${lib.optionalString stdenv.hostPlatform.isElf ''
          add_rpaths() {
            local target="$1"
            shift
            local existing
            existing=$(patchelf --print-rpath "$target")
            for dir in "$@"; do
              case ":$existing:" in
                *":$dir:"*) ;;
                *)
                  patchelf --add-rpath "$dir" "$target"
                  existing="$existing:$dir"
                  ;;
              esac
            done
          }
          add_rpaths "$out/lib/julia/libjulia-internal.so" ${
            lib.concatMapStringsSep " " (p: ''"${lib.getLib p}/lib"'') networkStackLibs
          }
          for target in "$out/lib/julia/libjulia-codegen.so" "$out/lib/julia/libLLVM.so" "$out/libexec/julia/lld" "$out/libexec/julia/dsymutil"; do
            if [ -e "$target" ]; then
              add_rpaths "$target" ${
                lib.concatMapStringsSep " " (p: ''"${lib.getLib p}/lib"'') compressionLibs
              }
            fi
          done
        ''}
        ${lib.optionalString stdenv.hostPlatform.isDarwin ''
          target=$(realpath "$out/lib/julia/libjulia-internal.dylib")
          test -f "$target"
          existing=$(${stdenv.cc.bintools.targetPrefix}otool -l "$target" | awk '/cmd LC_RPATH/{getline; getline; print $2}')
          for dir in ${lib.concatMapStringsSep " " (p: ''"${lib.getLib p}/lib"'') networkStackLibs}; do
            if ! printf '%s\n' "$existing" | grep -Fxq "$dir"; then
              ${stdenv.cc.bintools.targetPrefix}install_name_tool -add_rpath "$dir" "$target"
              existing="$existing"$'\n'"$dir"
            fi
          done
          codesign -s - --force "$target"
        ''}
      '';

    # tests are flaky for aarch64-linux on hydra
    # some tests not working on aarch64-darwin for unrelated reasons
    # (still run postInstallCheck smoke tests on Darwin for 1.12+)
    doInstallCheck =
      (
        stdenv.hostPlatform.isLinux && (lib.versionAtLeast version "1.10" || !stdenv.hostPlatform.isAarch64)
      )
      || (stdenv.hostPlatform.isDarwin && useSystemNetworkStack);

    preInstallCheck =
      lib.optionalString useSystemNetworkStack ''
        # Set in env for the build only. Leaving it set would hide missing
        # RUNPATH entries from the checks below.
        unset ${if stdenv.hostPlatform.isDarwin then "DYLD_FALLBACK_LIBRARY_PATH" else "LD_LIBRARY_PATH"}
      ''
      + ''
        export JULIA_TEST_USE_MULTIPLE_WORKERS="true"
        # Some tests require read/write access to $HOME.
        # And $HOME cannot be equal to $TMPDIR as it causes test failures
        export HOME=$(mktemp -d)
      '';

    installCheckPhase = ''
      runHook preInstallCheck
    ''
    + lib.optionalString (stdenv.hostPlatform.isLinux || !useSystemNetworkStack) ''
      # Command lifted from `test/Makefile`.
      $out/bin/julia \
        --check-bounds=yes \
        --startup-file=no \
        --depwarn=error \
        $out/share/julia/test/runtests.jl \
        --skip internet_required ${toString skip_tests}
    ''
    + ''
      runHook postInstallCheck
    '';

    dontStrip = true;

    enableParallelBuilding = true;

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
  }
  // lib.optionalAttrs useSystemNetworkStack {
    postInstallCheck = ''
      # Smoke-test that devendored stdlib JLL stubs can be loaded and dlopened
      $out/bin/julia --startup-file=no -e '
        using OpenSSL_jll, LibCURL_jll, LibGit2_jll, LibSSH2_jll, nghttp2_jll, Zlib_jll
        ${lib.optionalString useSystemZstd "using Zstd_jll"}
        using LibGit2
        mktempdir() do dir
          src = joinpath(dir, "src")
          dst = joinpath(dir, "dst")
          repo = LibGit2.init(src)
          write(joinpath(src, "hello.txt"), "ok\n")
          LibGit2.add!(repo, "hello.txt")
          sig = LibGit2.Signature("Nix", "nix@localhost")
          LibGit2.commit(repo, "init"; author=sig, committer=sig)
          close(repo)
          cloned = LibGit2.clone(src, dst)
          @assert read(joinpath(dst, "hello.txt"), String) == "ok\n"
          close(cloned)
        end
      '
      if [ -f "$out/libexec/julia/lld" ]; then
        "$out/libexec/julia/lld" -flavor gnu --version
      fi
      if [ -f "$out/libexec/julia/dsymutil" ]; then
        "$out/libexec/julia/dsymutil" --version
      fi
      ${lib.optionalString useSystemZstd ''
        "$out/libexec/julia/zstd" --version
        "$out/libexec/julia/zstdmt" --version
      ''}
    '';
  }
)
