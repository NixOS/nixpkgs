{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  pkg-config,
  blas,
  lapack,
  testers,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "fenics-basix";
  version = "0.12.0";

  src = fetchFromGitHub {
    owner = "fenics";
    repo = "basix";
    tag = "v${finalAttrs.version}";
    hash = "sha256-Fu3XyoUllNIhI1ppgWgtyAk1k3JHYfxYOryjs9Xg6eg=";
  };

  strictDeps = true;
  __structuredAttrs = true;

  nativeBuildInputs = [
    cmake
    pkg-config
  ];

  buildInputs = [
    blas
    lapack
  ];

  cmakeDir = "../cpp";

  cmakeFlags = [
    # Prefer finding BLAS and LAPACK via pkg-config.
    # Avoid using the Accelerate.framework from the Darwin SDK.
    # Also, avoid mistaking BLAS for LAPACK.
    (lib.cmakeBool "BLA_PREFER_PKGCONFIG" true)
    (lib.cmakeFeature "CMAKE_INSTALL_LIBDIR" "lib")
    (lib.cmakeFeature "CMAKE_INSTALL_INCLUDEDIR" "include")
  ];

  passthru.tests = {
    pkg-config = testers.hasPkgConfigModules {
      package = finalAttrs.finalPackage;
    };
    cmake-config = testers.hasCmakeConfigModules {
      package = finalAttrs.finalPackage;
    };
  };

  meta = {
    homepage = "https://fenicsproject.org";
    downloadPage = "https://github.com/fenics/basix";
    description = "Finite element definition and tabulation runtime library";
    changelog = "https://github.com/fenics/basix/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
    platforms = lib.platforms.unix;
    pkgConfigModules = [ "basix" ];
    cmakeConfigModules = [ "Basix" ];
    maintainers = with lib.maintainers; [ qbisi ];
  };
})
