{
  lib,
  llvmPackages,
  fetchFromGitHub,
  fetchpatch,
  re2c,
  z3,
  hiredis,
  cmake,
  ninja,
  perl,
  python3,
  nix-update-script,
}:
llvmPackages.stdenv.mkDerivation (finalAttrs: {
  pname = "alive2";
  version = "23.0";

  strictDeps = true;
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "AliveToolkit";
    repo = "alive2";
    tag = "v${finalAttrs.version}";
    hash = "sha256-Aaktd78j9lwcme8HS6+Ex1vL9++V71q2vt1hYMVMsCI=";
  };

  patches = [
    # Fix value conversion of null splat vectors on LLVM 23
    (fetchpatch {
      url = "https://github.com/AliveToolkit/alive2/commit/c5619c8a99b3cb9d4adb656e067297ecd8afd3f4.patch";
      hash = "sha256-SslwA3PF+FkmroupJMI/gaUqchHOXb6o0TQszav+7WY=";
    })
    # Support LLVM Attribute::NoFree for LLVM 23 tests. Kept as a local patch
    # instead of fetchpatch because upstream's commit (168974ae) also adds
    # Attribute::NoFreeObj, which does not exist until LLVM 24.
    ./support-nofree.patch
  ];

  nativeBuildInputs = [
    cmake
    ninja
    re2c
  ];

  buildInputs = [
    z3
    hiredis
    llvmPackages.llvm
  ];

  cmakeFlags = [
    (lib.cmakeFeature "BUILD_TV" "1")
  ];

  postPatch = ''
    substituteInPlace CMakeLists.txt \
      --replace-fail '-Werror' "" \
      --replace-fail 'find_package(Git REQUIRED)' ""
    substituteInPlace scripts/alivecc.in \
      --replace-fail '@LLVM_BINARY_DIR@/bin/clang' '${lib.getExe' llvmPackages.stdenv.cc "clang"}'
    substituteInPlace scripts/opt-alive.sh.in \
      --replace-fail '@LLVM_BINARY_DIR@/bin/opt' '${lib.getExe' llvmPackages.llvm "opt"}'
  '';

  env = {
    ALIVE2_HOME = "$PWD";
    LLVM2_HOME = "${llvmPackages.llvm}";
    LLVM2_BUILD = "$LLVM2_HOME/build";
  };

  preConfigure = ''
    appendToVar cmakeFlags "-DTEST_NTHREADS=$NIX_BUILD_CORES"
  '';

  preBuild = ''
    mkdir -p build
  '';

  doCheck = true;
  checkTarget = "check";
  nativeCheckInputs = [
    perl
    python3
  ];
  preCheck = ''
    patchShebangs opt-alive-test.sh alivecc alive++
  '';

  installPhase = ''
    runHook preInstall
    mkdir -p $out/bin
    cp alive alive-jobserver alive-tv $out/bin/
    rm -rf $out/bin/CMakeFiles $out/bin/*.o
    runHook postInstall
  '';

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Automatic verification of LLVM optimizations";
    homepage = "https://github.com/AliveToolkit/alive2";
    license = lib.licenses.mit;
    platforms = lib.platforms.all;
    mainProgram = "alive";
    maintainers = with lib.maintainers; [ shogo ];
    teams = [ lib.teams.ngi ];
  };
})
