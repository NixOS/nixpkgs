{
  lib,
  stdenv,
  fetchFromGitHub,
  fetchpatch,
  cmake,
  validatePkgConfig,
  testers,
  nix-update-script,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "urdfdom-headers";
  version = "3.0.1";

  src = fetchFromGitHub {
    owner = "ros";
    repo = "urdfdom_headers";
    tag = finalAttrs.version;
    hash = "sha256-02tzejgWhcN74ybqq3tJno/xXJkyOQjnGkdSS2ncxVs=";
  };

  patches = [
    # Fix CMake relative install dir assumptions (https://github.com/ros/urdfdom_headers/pull/66)
    (fetchpatch {
      url = "https://github.com/ros/urdfdom_headers/commit/fa89f2d4744839827f41579004537c966a097681.patch";
      hash = "sha256-w6PPKCpbR4dGsudVEz+SO9ylXVayLPRAl3VvpMt4DHo=";
    })
  ];

  nativeBuildInputs = [
    cmake
    validatePkgConfig
  ];

  passthru = {
    tests = {
      cmake-config = testers.hasCmakeConfigModules {
        package = finalAttrs.finalPackage;
      };
    };
    updateScript = nix-update-script { };
  };

  strictDeps = true;
  __structuredAttrs = true;

  meta = {
    changelog = "https://github.com/ros/urdfdom_headers/blob/rolling/CHANGELOG.rst";
    description = "URDF (U-Robot Description Format) headers provides core data structure headers for URDF";
    homepage = "https://github.com/ros/urdfdom_headers";
    license = lib.licenses.bsd3;
    maintainers = with lib.maintainers; [
      lopsided98
      nim65s
    ];
    platforms = lib.platforms.all;
    cmakeConfigModules = [ "urdfdom_headers" ];
  };
})
