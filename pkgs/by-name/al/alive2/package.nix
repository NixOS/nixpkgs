{
  lib,
  llvmPackages_21,
  fetchFromGitHub,
  re2c,
  z3,
  hiredis,
  cmake,
  ninja,
  perl,
  python3,
  nix-update-script,
}:
let
  # pin to llvm_21 as alive2 v21 fails tests on llvm >= 22
  # unpin when updating to a release matching default llvmPackages
  llvmPackages = llvmPackages_21;
in
llvmPackages.stdenv.mkDerivation (finalAttrs: {
  pname = "alive2";
  version = "21.0";

  strictDeps = true;
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "AliveToolkit";
    repo = "alive2";
    tag = "v${finalAttrs.version}";
    hash = "sha256-LL6/Epn6iHQJGKb8PX+U6zvXK/WTlvOIJPr6JuGRsSU=";
  };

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
