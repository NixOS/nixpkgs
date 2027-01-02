{
  lib,
  stdenv,
  fetchFromGitHub,
  boost,
  cmake,
  eigen,
  jrl-cmakemodules,
  assimp,
  octomap,
  qhull,
  zlib,

  withDoc ? stdenv.hostPlatform == stdenv.buildPlatform,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "coal";
  version = "3.0.4";

  __structuredAttrs = true;
  strictDeps = true;

  src = fetchFromGitHub {
    owner = "coal-library";
    repo = "coal";
    tag = "v${finalAttrs.version}";
    hash = "sha256-lCTybqJPP7CuqdACjzuiR/kufu6fJxKhpa71/Z3oWXA=";
  };

  patches = [
    # Fix an out-of-bounds read in OcTree::tobytes() that crashes on Darwin.
    # https://github.com/coal-library/coal/issues/835
    ./fix-octree-tobytes.patch
  ];

  nativeBuildInputs = [
    cmake
  ]
  ++ lib.optionals withDoc jrl-cmakemodules.docsNativeBuildInputs;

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
  ];

  cmakeFlags = [
    (lib.cmakeBool "COAL_BACKWARD_COMPATIBILITY_WITH_HPP_FCL" true)
    (lib.cmakeBool "COAL_HAS_QHULL" true)
    (lib.cmakeBool "INSTALL_DOCUMENTATION" withDoc)
    (lib.cmakeBool "BUILD_PYTHON_INTERFACE" false)
  ]
  ++ lib.optionals withDoc jrl-cmakemodules.docsCmakeFlags;

  doCheck = true;

  outputs = [
    "dev"
    "out"
  ]
  ++ lib.optional withDoc "doc";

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
