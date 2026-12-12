{
  lib,
  stdenv,
  fetchFromGitHub,
  fetchpatch,
  jemalloc,
  pkg-config,
  nixosTests,
  tcl,
  which,
  ps,
  getconf,
  python3Packages,
  withSystemd ? lib.meta.availableOn stdenv.hostPlatform systemdLibs,
  systemdLibs,
  # dependency ordering is broken at the moment when building with openssl
  tlsSupport ? !stdenv.hostPlatform.isStatic,
  openssl,

  # Using system jemalloc fixes cross-compilation and various setups.
  # However the experimental 'active defragmentation' feature of valkey requires
  # their custom patched version of jemalloc.
  useSystemJemalloc ? true,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "valkey";
  version = "9.2.0";

  src = fetchFromGitHub {
    owner = "valkey-io";
    repo = "valkey";
    rev = finalAttrs.version;
    hash = "sha256-w64NFcv8n2+gdAOZpc6uWzbd2uoGcevD4ooXS3gh9oY=";
  };

  patches = [
    # valkey builds with -Werror=deprecated-declarations, so grab the
    # conditional usage of non-deprecated functions in openssl 4+
    (fetchpatch {
      name = "openssl4-compat.patch";
      url = "https://github.com/valkey-io/valkey/commit/aee49d498e9d3048c79cb708db00f364ce27b89e.patch";
      hash = "sha256-tkATxFVKdRRMebjDs1//ylT1KT8NdyKuaPPCTRyVgkM=";
    })
  ]
  ++ lib.optional useSystemJemalloc ./use_system_jemalloc.patch;

  nativeBuildInputs = [ pkg-config ];

  buildInputs =
    lib.optional useSystemJemalloc jemalloc
    ++ lib.optional withSystemd systemdLibs
    ++ lib.optional tlsSupport openssl;

  strictDeps = true;

  preBuild = lib.optionalString stdenv.hostPlatform.isDarwin ''
    substituteInPlace src/Makefile --replace-fail "-flto" ""
  '';

  # More cross-compiling fixes.
  makeFlags = [
    "PREFIX=${placeholder "out"}"
  ]
  ++ lib.optionals (stdenv.buildPlatform != stdenv.hostPlatform) [
    "AR=${stdenv.cc.targetPrefix}ar"
    "RANLIB=${stdenv.cc.targetPrefix}ranlib"
  ]
  ++ lib.optionals withSystemd [ "USE_SYSTEMD=yes" ]
  ++ lib.optionals tlsSupport [ "BUILD_TLS=yes" ];

  enableParallelBuilding = true;

  env.NIX_CFLAGS_COMPILE = toString (lib.optionals stdenv.cc.isClang [ "-std=c11" ]);

  # Tests are in the `tests` passthru derivation: the suite is very large and significantly slows down the build.
  doCheck = false;

  nativeCheckInputs = [
    which
    tcl
    ps
  ]
  ++ lib.optionals stdenv.hostPlatform.isStatic [ getconf ];
  checkPhase = ''
    runHook preCheck

    # disable test "Connect multiple replicas at the same time": even
    # upstream find this test too timing-sensitive
    substituteInPlace tests/integration/replication.tcl \
      --replace-fail 'foreach mdl {no yes} dualchannel {no yes}' 'foreach mdl {} dualchannel {}'

    substituteInPlace tests/support/server.tcl \
      --replace-fail 'exec /usr/bin/env' 'exec env'

    # /bin/kill does not exist in the sandbox, so write loads were never stopped
    substituteInPlace tests/support/util.tcl \
      --replace-fail 'exec /bin/kill' 'exec kill'

    sed -i '/^proc wait_load_handlers_disconnected/{n ; s/wait_for_condition 50 100/wait_for_condition 50 500/; }' \
      tests/support/util.tcl

    CLIENTS="$NIX_BUILD_CORES"
    if (( $CLIENTS > 4)); then
      CLIENTS=4
    fi

    # Skip some more flaky tests.
    # Skip test requiring custom jemalloc (unit/memefficiency, unit/type/string).
    ./runtest \
      --no-latency \
      --timeout 2000 \
      --clients "$CLIENTS" \
      --tags -leaks \
      --skipunit unit/memefficiency \
      --skipunit unit/type/string \
      --skipunit integration/failover \
      --skipunit integration/aof-multi-part \
      --skipunit integration/dual-channel-replication

    runHook postCheck
  '';

  passthru = {
    tests = {
      valkey = nixosTests.valkey;
      unitTests = finalAttrs.finalPackage.overrideAttrs { doCheck = true; };
      valkey-python = python3Packages.valkey;
    };
    serverBin = "valkey-server";
  };

  meta = {
    homepage = "https://valkey.io/";
    description = "High-performance data structure server that primarily serves key/value workloads";
    license = lib.licenses.bsd3;
    platforms = lib.platforms.all;
    teams = [ lib.teams.redis ];
    changelog = "https://github.com/valkey-io/valkey/releases/tag/${finalAttrs.version}";
    mainProgram = "valkey-cli";
  };
})
