{
  lib,
  stdenv,
  fetchFromGitHub,

  # nativeBuildInputs
  cmake,
  doxygen,

  # buildInputs
  boost,
  eigen_5,
  flann,
  yaml-cpp,

  # passthru
  nix-update-script,
}:
stdenv.mkDerivation (finalAttrs: {
  pname = "ompl";
  version = "2.0.2";

  strictDeps = true;
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "ompl";
    repo = "ompl";
    tag = finalAttrs.version;
    hash = "sha256-tG+XXbAlehdOTgRM5prlL+9TJlkav2YMEXLQ0ZSbzjo=";
  };

  nativeBuildInputs = [
    cmake
    doxygen
  ];

  buildInputs = [
    boost
    flann
    yaml-cpp
  ];

  propagatedBuildInputs = [
    eigen_5
  ];

  cmakeFlags = [
    (lib.cmakeBool "OMPL_BUILD_DEMOS" false)
  ];

  passthru = {
    updateScript = nix-update-script { };
  };

  meta = {
    description = "Library of sampling-based motion algorithms for robotics";
    homepage = "https://github.com/ompl/ompl";
    changelog = "https://github.com/ompl/ompl/blob/${finalAttrs.src.rev}/CHANGELOG.md";
    license = lib.licenses.bsd3;
    maintainers = [ lib.maintainers.evanwporter ];
    platforms = lib.platforms.all;
  };
})
