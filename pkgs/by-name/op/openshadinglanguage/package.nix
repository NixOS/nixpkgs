{
  bison,
  cmake,
  fetchFromGitHub,
  flex,
  hexdump,
  lib,
  libxml2,
  llvmPackages,
  openexr,
  openimageio,
  partio,
  pugixml,
  python3Packages,
  robin-map,
  stdenv,
  zlib,
}:

let
  inherit (llvmPackages) clang libclang llvm;
in
stdenv.mkDerivation (finalAttrs: {
  pname = "openshadinglanguage";
  version = "1.15.8.0";

  src = fetchFromGitHub {
    owner = "AcademySoftwareFoundation";
    repo = "OpenShadingLanguage";
    tag = "v${finalAttrs.version}";
    hash = "sha256-+SJjrqcbtAlYbZQ4f0FnJ1rNlzRzmtWjJPzKxvx4g2c=";
  };

  patches = [ ./libclang-no-shared.patch ];

  cmakeFlags = [
    (lib.cmakeBool "LLVM_STATIC" true)
    (lib.cmakeBool "USE_QT" false)

    # Build system implies llvm-config and llvm-as are in the same directory.
    # Override defaults.
    (lib.cmakeFeature "LLVM_BC_GENERATOR" "${clang}/bin/clang++")
    (lib.cmakeFeature "LLVM_DIRECTORY" "${llvm}")
    (lib.cmakeFeature "LLVM_CONFIG" "${lib.getDev llvm}/bin/llvm-config")
  ];

  postPatch = ''
    substituteInPlace src/cmake/modules/FindLLVM.cmake \
      --replace-fail "NO_DEFAULT_PATH" ""
  '';

  preConfigure = ''
    patchShebangs src/liboslexec/serialize-bc.bash
  '';

  strictDeps = true;
  __structuredAttrs = true;

  nativeBuildInputs = [
    bison
    cmake
    flex
    python3Packages.python
  ];

  buildInputs = [
    hexdump
    libclang
    libxml2
    llvm
    openexr
    openimageio
    partio
    pugixml
    python3Packages.pybind11
    robin-map
    zlib
  ];

  propagatedBuildInputs = [
    python3Packages.openimageio
  ];

  postFixup = ''
    substituteInPlace "$out"/lib/pkgconfig/*.pc \
      --replace '=''${exec_prefix}//' '=/'
  '';

  meta = {
    description = "Advanced shading language for production GI renderers";
    homepage = "http://openshadinglanguage.org";
    maintainers = [ lib.maintainers.amarshall ];
    license = lib.licenses.bsd3;
    platforms = lib.platforms.unix;
  };
})
