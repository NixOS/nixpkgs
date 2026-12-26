{
  stdenv,
  fetchFromGitHub,
  cmake,
  pkg-config,
  libxcb,
  libxau,
  libxdmcp,
  lib,
  testers,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "libclipboard";
  version = "1.1";

  __structuredAttrs = true;
  strictDeps = true;

  src = fetchFromGitHub {
    owner = "jtanx";
    repo = "libclipboard";
    tag = "v${finalAttrs.version}";
    hash = "sha256-553hNG8QUlt/Aff9EKYr6w279ELr+2MX7nh1SKIklhA=";
  };

  postPatch = ''
    substituteInPlace CMakeLists.txt \
      --replace-fail "cmake_minimum_required(VERSION 2.8)" "cmake_minimum_required(VERSION 3.10)" \
      --replace-fail "set(LIBCLIPBOARD_VERSION_MINOR 0" "set(LIBCLIPBOARD_VERSION_MINOR 1"
  '';

  buildInputs = [
    libxcb
    libxau
    libxdmcp
  ];

  nativeBuildInputs = [
    cmake
    pkg-config
  ];

  cmakeFlags = [ (lib.cmakeBool "BUILD_SHARED_LIBS" true) ];

  outputs = [
    "out"
    "dev"
  ];

  passthru.tests.pkg-config = testers.hasPkgConfigModules {
    package = finalAttrs.finalPackage;
    versionCheck = true;
  };

  meta = {
    description = "Lightweight cross-platform clipboard library";
    homepage = "https://jtanx.github.io/libclipboard";
    changelog = "https://github.com/jtanx/libclipboard/releases/tag/${finalAttrs.src.rev}";
    platforms = lib.platforms.unix;
    license = lib.licenses.mit;
    maintainers = [ lib.maintainers.sigmanificient ];
    pkgConfigModules = [ "libclipboard" ];
  };
})
