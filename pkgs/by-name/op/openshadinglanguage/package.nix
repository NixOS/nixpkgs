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
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
=======
    (lib.cmakeFeature "LLVM_CONFIG" "${lib.getDev llvm}/bin/llvm-config")
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    (lib.cmakeFeature "LLVM_CONFIG" "${lib.getDev llvm}/bin/llvm-config")
=======
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  ];

  postPatch = ''
    substituteInPlace src/cmake/modules/FindLLVM.cmake \
      --replace-fail "NO_DEFAULT_PATH" ""
  '';

  preConfigure = ''
    patchShebangs src/liboslexec/serialize-bc.bash
  '';

<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
=======
  strictDeps = true;
  __structuredAttrs = true;

>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  strictDeps = true;
  __structuredAttrs = true;

=======
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  nativeBuildInputs = [
    bison
    cmake
    flex
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
=======
    python3Packages.python
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    python3Packages.python
=======
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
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
