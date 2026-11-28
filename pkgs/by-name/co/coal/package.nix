{
  lib,
  stdenv,
  fetchFromGitHub,
  boost,
  eigen,
  jrl-cmakemodules,
  llvmPackages,
  assimp,
  octomap,
  qhull,
  zlib,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "coal";
  version = "3.0.4";

  src = fetchFromGitHub {
    owner = "coal-library";
    repo = "coal";
    tag = "v${finalAttrs.version}";
    hash = "sha256-lCTybqJPP7CuqdACjzuiR/kufu6fJxKhpa71/Z3oWXA=";
  };

  # fix octomap v2 support
  # ref. https://github.com/coal-library/coal/issues/928
  postPatch = ''
    substituteInPlace CMakeLists.txt --replace-fail \
      "ADD_PROJECT_DEPENDENCY(octomap 1.8.0 PKG_CONFIG_REQUIRES \"octomap >= 1.8\")" \
      "ADD_PROJECT_DEPENDENCY(octomap REQUIRED CONFIG)"

    substituteInPlace src/CMakeLists.txt --replace-fail \
      "TARGETS octomap" \
      "TARGETS octomap::octomap"
  '';

  strictDeps = true;

  nativeBuildInputs = jrl-cmakemodules.docsNativeBuildInputs;

  buildInputs = [
    jrl-cmakemodules
  ];

  propagatedBuildInputs = [
    assimp
    octomap
    qhull
    zlib
    boost
    eigen
  ]
  ++ lib.optional (stdenv.cc.isClang && octomap.passthru.enableOpenmp) llvmPackages.openmp;

  cmakeFlags = jrl-cmakemodules.docsCmakeFlags ++ [
    (lib.cmakeBool "COAL_BACKWARD_COMPATIBILITY_WITH_HPP_FCL" true)
    (lib.cmakeBool "COAL_HAS_QHULL" true)
    (lib.cmakeBool "INSTALL_DOCUMENTATION" true)
    (lib.cmakeBool "BUILD_PYTHON_INTERFACE" false)
  ];

  doCheck = true;

  outputs = [
    "dev"
    "out"
    "doc"
  ];
  postFixup = ''
    moveToOutput share/ament_index "$dev"
    moveToOutput share/coal "$dev"
  '';

  meta = {
    description = "Collision Detection Library, previously hpp-fcl";
    homepage = "https://github.com/coal-library/coal";
    changelog = "https://github.com/coal-library/coal/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.bsd3;
    maintainers = with lib.maintainers; [ nim65s ];
    platforms = lib.platforms.unix;
  };
})
