{
  lib,
  stdenv,
  fetchurl,
  fetchpatch2,
  fetchFromGitHub,
  python3,
  abseil-cpp,
  ada,
  brotli,
  c-ares,
  gtest,
  hdrhistogram_c,
  libffiReal,
  libhwy,
  libuv,
  lief,
  llhttp,
  merve,
  nbytes,
  nghttp2,
  openssl,
  simdjson,
  simdutf,
  sqlite,
  temporal_capi,
  uvwasi,
  zlib,
  zstd,
  icu,
  bashNonInteractive,
  ninja,
  pkgconf,
  unixtools,
  runCommand,
  buildPackages,
  testers,
  # for `.pkgs` attribute
  callPackage,
  # Updater dependencies
  writeScript,
  coreutils,
  gnugrep,
  jq,
  curl,
  common-updater-scripts,
  runtimeShell,
  gnupg,
  installShellFiles,
  darwin,
}:

{
  version,
  sha256,
  patches ? [ ],
}@args:

let

  majorVersion = lib.versions.major version;
  minorVersion = lib.versions.minor version;

  pname = "nodejs-slim";

  canExecute = stdenv.buildPlatform.canExecute stdenv.hostPlatform;
  emulator = stdenv.hostPlatform.emulator buildPackages;
  canEmulate = stdenv.hostPlatform.emulatorAvailable buildPackages;
  buildNode = buildPackages."${pname}_${majorVersion}";

  # See valid_os and valid_arch in configure.py.
  destOS =
    let
      platform = stdenv.hostPlatform;
    in
    if platform.isiOS then
      "ios"
    else if platform.isAndroid then
      "android"
    else if platform.isWindows then
      "win"
    else if platform.isDarwin then
      "mac"
    else if platform.isLinux then
      "linux"
    else if platform.isOpenBSD then
      "openbsd"
    else if platform.isFreeBSD then
      "freebsd"
    else
      throw "unsupported os ${platform.uname.system}";
  destARMFPU =
    let
      platform = stdenv.hostPlatform;
    in
    if platform.isAarch32 && platform ? gcc.fpu then
      lib.throwIfNot (builtins.elem platform.gcc.fpu [
        "vfp"
        "vfpv2"
        "vfpv3"
        "vfpv3-d16"
        "neon"
      ]) "unsupported ARM FPU ${platform.gcc.fpu}" platform.gcc.fpu
    else
      null;
  destARMFloatABI =
    let
      platform = stdenv.hostPlatform;
    in
    if platform.isAarch32 && platform ? gcc.float-abi then
      lib.throwIfNot (builtins.elem platform.gcc.float-abi [
        "soft"
        "softfp"
        "hard"
      ]) "unsupported ARM float ABI ${platform.gcc.float-abi}" platform.gcc.float-abi
    else
      null;
  # TODO: also handle MIPS flags (mips_arch, mips_fpu, mips_float_abi).

  useSharedAbseilAndHighway = lib.versionAtLeast version "26.9";
  useSharedAdaAndSimdjson = lib.versionAtLeast version "22.2";
  useSharedSimdutf = lib.versionAtLeast version "26.10";
  useSharedFFI = lib.versionAtLeast version "26.1";
  useSharedGtestAndHistogram = lib.versionAtLeast version (
    if majorVersion == "24" then "24.14.0" else "25.4"
  );
  useSharedNBytes = lib.versionAtLeast version (if majorVersion == "24" then "24.14.0" else "25.5");
  useSharedLief = lib.versionAtLeast version "25.6";
  useSharedMerve = lib.versionAtLeast version (if majorVersion == "24" then "24.14.0" else "25.6.1");
  useSharedSQLite = lib.versionAtLeast version "22.5";
  useSharedTemporal = lib.versionAtLeast version "26";
  useSharedZstd = lib.versionAtLeast version "22.15";

  sharedLibDeps = {
    inherit
      brotli
      libuv
      nghttp2
      openssl
      uvwasi
      zlib
      ;
    cares = c-ares;
    http-parser = llhttp;
  }
  // (lib.optionalAttrs useSharedAbseilAndHighway {
    abseil = abseil-cpp;
    highway = libhwy;
  })
  // (lib.optionalAttrs useSharedAdaAndSimdjson {
    inherit
      ada
      simdjson
      ;
  })
  // (lib.optionalAttrs useSharedSimdutf {
    inherit simdutf;
  })
  // (lib.optionalAttrs useSharedSQLite {
    inherit sqlite;
  })
  // (lib.optionalAttrs useSharedTemporal {
    inherit temporal_capi;
  })
  // (lib.optionalAttrs useSharedGtestAndHistogram {
    hdr-histogram = hdrhistogram_c;
  })
  // (lib.optionalAttrs useSharedFFI {
    ffi = libffiReal;
  })
  // (lib.optionalAttrs useSharedLief {
    inherit lief;
  })
  // (lib.optionalAttrs useSharedNBytes {
    inherit nbytes;
  })
  // (lib.optionalAttrs useSharedMerve {
    # Merve cannot be built with simdutf_6, and upstream also disables simdutf support on the 24.x branch
    merve = if majorVersion == "24" then (merve.override { simdutf = null; }) else merve;
  })
  // (lib.optionalAttrs useSharedZstd {
    inherit zstd;
  });
  sharedCheckLibDeps = lib.optionalAttrs useSharedGtestAndHistogram {
    # Only linked into cctest, so only needed when running checks.
    inherit gtest;
  };

  sharedLibInputs = [ icu ] ++ builtins.attrValues sharedLibDeps;

  bundlesCorepack = !lib.versionAtLeast version "25.0.0";

  # Currently stdenv sets CC/LD/AR/etc environment variables to program names
  # instead of absolute paths. If we add cctools to nativeBuildInputs, that
  # would shadow stdenv’s bintools and potentially break other parts of the
  # build. The correct behavior is to use absolute paths, and there is a PR for
  # that, see https://github.com/NixOS/nixpkgs/pull/314920. As a temporary
  # workaround, we use only a single program we need (and that is not part of
  # the stdenv).
  darwin-cctools-only-libtool =
    # Would be nice to have onlyExe builder similar to onlyBin…
    runCommand "darwin-cctools-only-libtool" { cctools = lib.getBin buildPackages.cctools; } ''
      mkdir -p "$out/bin"
      ln -s "$cctools/bin/libtool" "$out/bin/libtool"
    '';

  # a script which claims to be a different script but switches to simply touching its output
  # when an environment variable is set. See CC_host, --cross-compiling, and postConfigure.
  touchScript =
    real:
    writeScript "touch-script" ''
      #!${stdenv.shell}
      if [ -z "$FAKE_TOUCH" ]; then
        exec "${real}" "$@"
      fi
      while [ "$#" != "0" ]; do
        if [ "$1" == "-o" ]; then
          shift
          touch "$1"
        fi
        shift
      done
    '';

  downloadDir = if lib.strings.hasInfix "-rc." version then "download/rc" else "dist";

  package = stdenv.mkDerivation (
    finalAttrs:
    let
      /**
        the final package fixed point, after potential overrides
      */
      self = finalAttrs.finalPackage;

      allSharedLibDeps = sharedLibDeps // lib.optionalAttrs self.doCheck sharedCheckLibDeps;
      pkgConfigSystemLibInputs =
        finalAttrs.buildInputs
        ++ (finalAttrs.propagatedBuildInputs or [ ])
        ++ lib.optionals self.doCheck finalAttrs.checkInputs;
    in
    {
      inherit pname version;

      src = fetchurl {
        url = "https://nodejs.org/${downloadDir}/v${version}/node-v${version}.tar.xz";
        inherit sha256;
      };

      strictDeps = true;

      env = {
        # Tell ninja to avoid ANSI sequences, otherwise we don’t see build
        # progress in Nix logs.
        #
        # Note: do not set TERM=dumb environment variable globally, it is used in
        # test-ci-js test suite to skip tests that otherwise run fine.
        NINJA = "TERM=dumb ninja";

        # configure.py queries pkg-config for every --shared-* lib (and needs it
        # for system-icu and shared abseil), then embeds the resulting -I/-L flags
        # in config.gypi, i.e. process.config in bin/node, which would keep the
        # -dev outputs in the runtime closure. The cc wrapper already passes these
        # paths, so have pkgconf treat them as system paths and omit them.
        PKG_CONFIG_SYSTEM_INCLUDE_PATH = lib.makeSearchPathOutput "dev" "include" pkgConfigSystemLibInputs;
        PKG_CONFIG_SYSTEM_LIBRARY_PATH = lib.concatStringsSep ":" [
          (lib.makeSearchPathOutput "dev" "lib" pkgConfigSystemLibInputs)
          (lib.makeLibraryPath pkgConfigSystemLibInputs)
        ];
      }
      // lib.optionalAttrs (!canExecute && !canEmulate) {
        # these are used in the --cross-compiling case. see comment at postConfigure.
        CC_host = touchScript "${buildPackages.stdenv.cc}/bin/cc";
        CXX_host = touchScript "${buildPackages.stdenv.cc}/bin/c++";
        AR_host = touchScript "${buildPackages.stdenv.cc}/bin/ar";
      };

      # NB: we need bash for npm (and corepack) outputs
      buildInputs = [ bashNonInteractive ] ++ sharedLibInputs;

      nativeBuildInputs = [
        installShellFiles
        ninja
        pkgconf
        python3
      ]
      ++ lib.optionals stdenv.buildPlatform.isDarwin [
        # gyp checks `sysctl -n hw.memsize` if `sys.platform == "darwin"`.
        unixtools.sysctl
      ]
      ++ lib.optionals stdenv.hostPlatform.isDarwin [
        # For gyp-mac-tool if `flavor == "mac"`.
        darwin-cctools-only-libtool
      ];

      # We currently rely on Makefile and stdenv for build phases, so do not let
      # ninja’s setup hook to override default stdenv phases.
      dontUseNinjaBuild = true;
      dontUseNinjaCheck = true;
      dontUseNinjaInstall = true;

      outputs = [
        "out"
        "libv8"
        "npm"
      ]
      ++ lib.optional bundlesCorepack "corepack"
      # Keep the inputs propagated by pkgsStatic out of the runtime closure.
      ++ lib.optional (stdenv.hostPlatform == stdenv.buildPlatform || stdenv.hostPlatform.isStatic) "dev";
      setOutputFlags = false;
      moveToDev = false;

      configureFlags = [
        "--ninja"
        "--with-intl=system-icu"
        "--openssl-use-def-ca-store"
        # --cross-compiling flag enables use of CC_host et. al
        (if canExecute || canEmulate then "--no-cross-compiling" else "--cross-compiling")
        "--dest-os=${destOS}"
        "--dest-cpu=${stdenv.hostPlatform.node.arch}"
      ]
      ++ lib.optionals (destARMFPU != null) [ "--with-arm-fpu=${destARMFPU}" ]
      ++ lib.optionals (destARMFloatABI != null) [ "--with-arm-float-abi=${destARMFloatABI}" ]
      ++ lib.optionals (!canExecute && canEmulate) [
        # Node.js requires matching bitness between build and host platforms, e.g.
        # for V8 startup snapshot builder (see tools/snapshot) and some other
        # tools. We apply a patch that runs these tools using a host platform
        # emulator and avoid cross-compiling altogether (from the build system’s
        # perspective).
        "--emulator=${emulator}"
      ]
      ++ lib.optional useSharedTemporal "--v8-enable-temporal-support"
      ++ lib.optionals stdenv.hostPlatform.isStatic [
        "--fully-static"
        "--shared-brotli-libname=brotlidec,brotlienc,brotlicommon"
      ]
      ++ lib.optionals (stdenv.hostPlatform.isRiscV64 && lib.versionAtLeast version "26") [
        # V8's Maglev riscv64 backend references an undefined
        # MacroAssembler::FloatMinMaxHelper<double>, breaking mksnapshot linking.
        "--v8-disable-maglev"
      ]
      ++ lib.optionals (lib.versionOlder version "19") [ "--without-dtrace" ]
      ++ lib.optionals (lib.versionAtLeast version "22") [ "--use-prefix-to-find-headers" ]
      ++ map (name: "--shared-${name}") (builtins.attrNames allSharedLibDeps);

      configurePlatforms = [ ];

      dontDisableStatic = true;
      # GYP treats --disable-shared as a filename.
      ${if stdenv.hostPlatform.isStatic then "dontAddStaticConfigureFlags" else null} = true;

      configureScript = "${python3.pythonOnBuildForHost.interpreter} configure.py";

      # In order to support unsupported cross configurations, we copy some intermediate executables
      # from a native build and replace all the build-system tools with a script which simply touches
      # its outfile. We have to indiana-jones-swap the build-system-targeted tools since they are
      # tested for efficacy at configure time.
      postConfigure = lib.optionalString (!canEmulate && !canExecute) ''
        cp ${buildNode.dev}/bin/* out/Release
        export FAKE_TOUCH=1
      '';

      enableParallelBuilding = true;

      # Don't allow enabling content addressed conversion as `nodejs`
      # checksums it's image before conversion happens and image loading
      # breaks:
      #   $ nix build -f. nodejs --arg config '{ contentAddressedByDefault = true; }'
      #   $ ./result/bin/node
      #   Check failed: VerifyChecksum(blob).
      __contentAddressed = false;

      passthru.interpreterName = "nodejs";

      setupHook = ./setup-hook.sh;

      pos = builtins.unsafeGetAttrPos "version" args;

      inherit patches;

      postPatch = ''
        substituteInPlace tools/install.py \
          --replace-fail '  corepack_files(options, action)' "  oip=options.install_path;options.install_path='$corepack';corepack_files(options, action);options.install_path=oip" \
          --replace-fail '  npm_files(options, action)' "  oip=options.install_path;options.install_path='$npm';npm_files(options, action);options.install_path=oip"
      ''
      + lib.optionalString stdenv.hostPlatform.isDarwin ''
        substituteInPlace test/parallel/test-macos-app-sandbox.js \
          --subst-var-by codesign '${darwin.sigtool}/bin/codesign'
      '';

      __darwinAllowLocalNetworking = true; # for tests
      __structuredAttrs = true; # for outputChecks

      doCheck = canExecute;
      checkInputs = builtins.attrValues sharedCheckLibDeps;

      # See https://github.com/nodejs/node/issues/22006
      enableParallelChecking = false;

      # Some dependencies required for tools/doc/node_modules (and therefore
      # test-addons, jstest and others) target are not included in the tarball.
      # Run test targets that do not require network access.
      checkTarget = lib.concatStringsSep " " (
        # Native add-ons are shared objects.
        lib.optionals (!stdenv.hostPlatform.isStatic) [
          "build-js-native-api-tests"
          "build-node-api-tests"
        ]
        ++ [
          "tooltest"
          "cctest"
        ]
        ++ lib.optional useSharedFFI "build-ffi-tests"
        ++ lib.optionals (!stdenv.buildPlatform.isDarwin || lib.versionAtLeast version "20") [
          # There are some test failures on macOS before v20 that are not worth the
          # time to debug for a version that would be eventually removed in less
          # than a year (Node.js 18 will be EOL at 2025-04-30). Note that these
          # failures are specific to Nix sandbox on macOS and should not affect
          # actual functionality.
          "test-ci-js"
        ]
      );

      checkFlags = [
        # Do not create __pycache__ when running tests.
        "PYTHONDONTWRITEBYTECODE=1"

        "FLAKY_TESTS=skip"
        # Skip some tests that are not passing in this context
        "CI_SKIP_TESTS=${
          lib.concatStringsSep "," (
            [
              # Tests don't work in sandbox.
              "test-child-process-exec-env"
              "test-child-process-uid-gid"
              "test-process-euid-egid"
              "test-process-uid-gid"
            ]
            ++ lib.optional (majorVersion == "22") "test-runner-watch-mode"
            ++ lib.optionals stdenv.hostPlatform.is32bit [
              # utime (actually utimensat) fails with EINVAL on 2038 timestamp
              "test-fs-utimes-y2K38"
            ]
            ++ lib.optionals stdenv.buildPlatform.isDarwin [
              # Disable tests that don’t work under macOS sandbox.
              "test-fs-promises-watch"
              "test-fs-watch"
              "test-fs-watch-encoding"
              "test-fs-watch-non-recursive"
              "test-fs-watch-recursive-add-file"
              "test-fs-watch-recursive-add-file-to-existing-subfolder"
              "test-fs-watch-recursive-add-file-to-new-folder"
              "test-fs-watch-recursive-add-file-with-url"
              "test-fs-watch-recursive-add-folder"
              "test-fs-watch-recursive-assert-leaks"
              "test-fs-watch-recursive-promise"
              "test-fs-watch-recursive-symlink"
              "test-fs-watch-recursive-sync-write"
              "test-fs-watch-recursive-update-file"
              "test-fs-watchfile"
              "test-os"
              "test-os-process-priority"
              "test-runner-run"
              "test-watch-mode-files_watcher"

              # This is failing on newer macOS versions, no fix has yet been provided upstream:
              "test-cluster-dgram-1"
            ]
            ++ lib.optionals stdenv.hostPlatform.isMusl [
              # Doesn't work in sandbox on x86_64.
              "test-dns-set-default-order"
            ]
            # Static musl's dlopen error omits the module filename.
            ++ lib.optionals (stdenv.hostPlatform.isStatic && stdenv.hostPlatform.isMusl) [
              "test-module-loading-error.js"
              "test-module-loading.js"
              "test-process-dlopen-error-message-crash.js"
            ]
            # These network/fetch/inspector tests fail on riscv64
            ++ lib.optionals (majorVersion == "24" && stdenv.hostPlatform.isRiscV64) [
              "test-fetch"
              "test-http2-allow-http1-upgrade-ws"
              "test-http-proxy-fetch"
              "test-https-proxy-fetch"
              "test-http-set-global-proxy-from-env-fetch"
              "test-http-set-global-proxy-from-env-fetch-default"
              "test-http-set-global-proxy-from-env-fetch-empty"
              "test-http-set-global-proxy-from-env-fetch-no-proxy"
              "test-http-set-global-proxy-from-env-fetch-restore"
              "test-http-set-global-proxy-from-env-override-fetch"
              "test-inspector-invalid-protocol"
              "test-inspector-network-content-type"
              "test-inspector-network-fetch"
              "test-inspector-network-websocket"
              "test-report-exclude-network"
              "test-tls-set-default-ca-certificates-append-fetch"
              "test-tls-set-default-ca-certificates-reset-fetch"
              "test-use-env-proxy-cli-http"
              "test-wasm-web-api"
            ]
            # Those are annoyingly flaky, but not enough to be marked as such upstream.
            ++ lib.optional (majorVersion == "22" && stdenv.hostPlatform.isRiscV64) "test-worker-messaging"
            ++ lib.optional (majorVersion == "24" && stdenv.hostPlatform.isx86_32) "test-watch-mode"
            ++ lib.optional (majorVersion == "26" && !stdenv.buildPlatform.isDarwin) "test-net-boundsocket"
            ++ lib.optional (
              majorVersion == "22" && stdenv.buildPlatform.isDarwin
            ) "test/sequential/test-http-server-request-timeouts-mixed.js"
          )
        }"
      ];

      outputChecks = {
        out = {
          disallowedReferences = [
            "libv8"
            "npm"
          ]
          ++ lib.optional bundlesCorepack "corepack";
          # See PKG_CONFIG_SYSTEM_INCLUDE_PATH.
          disallowedRequisites = map (dep: dep.dev) (lib.filter (dep: dep ? dev) sharedLibInputs);
        };
        corepack = {
          disallowedReferences = [
            "libv8"
            "npm"
          ];
        };
        libv8 = {
          disallowedReferences = [
            "out"
            "npm"
          ]
          ++ lib.optional bundlesCorepack "corepack";
        };
        npm = {
          disallowedReferences = [
            "libv8"
          ]
          ++ lib.optional bundlesCorepack "corepack";
        };
      };

      sandboxProfile = ''
        (allow file-read*
          (literal "/Library/Keychains/System.keychain")
          (literal "/private/var/db/mds/system/mdsDirectory.db")
          (literal "/private/var/db/mds/system/mdsObject.db"))

        ; Allow files written by Module Directory Services (MDS), which is used
        ; by Security.framework: https://apple.stackexchange.com/a/411476
        ; These rules are based on the system sandbox profiles found in
        ; /System/Library/Sandbox/Profiles.
        (allow file-write*
          (regex #"^/private/var/folders/[^/]+/[^/]+/C/mds/mdsDirectory\.db$")
          (regex #"^/private/var/folders/[^/]+/[^/]+/C/mds/mdsObject\.db_?$")
          (regex #"^/private/var/folders/[^/]+/[^/]+/C/mds/mds\.lock$"))

        (allow mach-lookup
          (global-name "com.apple.FSEvents")
          (global-name "com.apple.SecurityServer")
          (global-name "com.apple.system.opendirectoryd.membership"))
      '';

      postInstall =
        let
          # nodejs_18 does not have node_js2c, and we don't want to rebuild the other ones
          # FIXME: fix this cleanly in staging
          tools =
            if majorVersion == "18" then
              "{bytecode_builtins_list_generator,mksnapshot,torque,gen-regexp-special-case}"
            else
              "{bytecode_builtins_list_generator,mksnapshot,torque,node_js2c,gen-regexp-special-case}";
        in
        lib.optionalString (stdenv.hostPlatform == stdenv.buildPlatform) ''
          mkdir -p $dev/bin
          cp out/Release/${tools} $dev/bin
        ''
        + ''

          ${lib.optionalString canExecute ''
            $out/bin/node --completion-bash > node.bash
            installShellCompletion node.bash
          ''}

          mkdir -p $npm/share/bash-completion/completions
          ln -s $npm/lib/node_modules/npm/lib/utils/completion.sh \
            $npm/share/bash-completion/completions/npm

          ${
            # node-gyp expects these headers in node_prefix (i.e. $out); the list matches
            # upstream's tools/install.py. Copied rather than linked so $out does
            # not depend on the -dev outputs (and through them zlib-static, openssl-bin).
            ''
              cp -R ${lib.getDev libuv}/include/* $out/include/node/
              cp -R ${lib.getDev openssl}/include/openssl $out/include/node/
              cp ${lib.getDev zlib}/include/{zconf,zlib}.h $out/include/node/
            ''}

          # assemble a static v8 library and put it in the 'libv8' output
          mkdir -p $libv8/lib
          pushd out/Release/obj
          find . -path "**/torque_*/**/*.o" -or -path "**/v8*/**/*.o" \
            -and -not -name "torque.*" \
            -and -not -name "mksnapshot.*" \
            -and -not -name "gen-regexp-special-case.*" \
            -and -not -name "bytecode_builtins_list_generator.*" \
            | sort -u >files
          test -s files # ensure that the list is not empty
          $AR -cqs $libv8/lib/libv8.a @files
          popd

          # copy v8 headers
          cp -r deps/v8/include $libv8/

          # create a pkgconfig file for v8
          major=$(grep V8_MAJOR_VERSION deps/v8/include/v8-version.h | cut -d ' ' -f 3)
          minor=$(grep V8_MINOR_VERSION deps/v8/include/v8-version.h | cut -d ' ' -f 3)
          patch=$(grep V8_PATCH_LEVEL deps/v8/include/v8-version.h | cut -d ' ' -f 3)
          mkdir -p $libv8/lib/pkgconfig
          cat > $libv8/lib/pkgconfig/v8.pc << EOF
          Name: v8
          Description: V8 JavaScript Engine
          Version: $major.$minor.$patch
          Libs: -L$libv8/lib -lv8 -pthread -licui18n -licuuc
          Cflags: -I$libv8/include
          EOF
        ''
        + lib.optionalString (stdenv.hostPlatform == stdenv.buildPlatform) ''
          cp -r $out/include $dev/include
        '';

      postFixup = ''
        HOST_PATH=$out/bin patchShebangs --host $out ${lib.optionalString bundlesCorepack "$corepack"} $npm

        for dir in "$npm/lib/node_modules/npm/man/"*; do
          mkdir -p $npm/share/man/$(basename "$dir")
          for page in "$dir"/*; do
            ln -rs $page $npm/share/man/$(basename "$dir")
          done
        done
      '';

      # reduces build time from ~90 to ~15 minutes on hydra
      requiredSystemFeatures = [ "big-parallel" ];

      passthru.tests = {
        version = testers.testVersion {
          package = self;
          version = "v${lib.head (lib.strings.splitString "-rc." version)}";
        };
      };

      passthru.updateScript = import ./update.nix {
        inherit
          writeScript
          common-updater-scripts
          coreutils
          curl
          fetchurl
          gnugrep
          gnupg
          jq
          runtimeShell
          ;
        inherit lib;
        inherit majorVersion;
      };

      meta = {
        description = "Event-driven I/O framework for the V8 JavaScript engine";
        homepage = "https://nodejs.org";
        changelog = "https://github.com/nodejs/node/releases/tag/v${version}";
        license = lib.licenses.mit;
        maintainers = with lib.maintainers; [ aduh95 ];
        # https://github.com/nodejs/node/blob/732ab9d658e057af5191d4ecd156d38487509462/BUILDING.md#platform-list
        platforms =
          (lib.lists.intersectLists (
            lib.platforms.linux ++ lib.platforms.darwin ++ lib.platforms.freebsd
          ) lib.platforms.littleEndian)
          ++ [ "s390x-linux" ];
        # Breaks constantly, should probably not be used
        badPlatforms = [ "i686-linux" ];
        # This broken condition is likely too conservative. Feel free to loosen it if it works.
        broken =
          !canExecute && !canEmulate && (stdenv.buildPlatform.parsed.cpu != stdenv.hostPlatform.parsed.cpu);
        mainProgram = "node";
        knownVulnerabilities = lib.optional (lib.versionOlder version "22") "This NodeJS release has reached its end of life. See https://nodejs.org/en/about/releases/.";
      };

      passthru.python = python3; # to ensure nodeEnv uses the same version
    }
  );
in
package
