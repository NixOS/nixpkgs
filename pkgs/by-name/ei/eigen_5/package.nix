{
  lib,

  stdenv,
  fetchFromGitLab,
  fetchpatch,
  nix-update-script,

  # nativeBuildInputs
  doxygen,
  cmake,
  graphviz,

  # passthru
  testers,

  withDoc ? true, # upstream disable for cross, even if it seems to build fine
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "eigen";
  version = "5.0.1";

  src = fetchFromGitLab {
    owner = "libeigen";
    repo = "eigen";
    tag = finalAttrs.version;
    hash = "sha256-8TW1MUXt2gWJmu5YbUWhdvzNBiJ/KIVwIRf2XuVZeqo=";
  };

  patches = [
    # merged upstream
    (fetchpatch {
      name = "fix-doc.patch";
      url = "https://gitlab.com/libeigen/eigen/-/commit/976f15ebca3f486902c3da4c98b8f92c3c4ed7a4.diff";
      hash = "sha256-/FSXhY+/ZRKfE/aIDAgP+DoNCtH8ikUItYGmfo+QH0E=";
    })
  ];

  outputs = [
    "out"
  ]
  ++ lib.optional withDoc "doc";

  nativeBuildInputs = [
    cmake
  ]
  ++ lib.optionals withDoc [
    doxygen
    graphviz
  ];

  strictDeps = true;

  cmakeFlags = [
    (lib.cmakeBool "EIGEN_BUILD_DOC" withDoc)
  ];

  postInstall = lib.optionalString withDoc ''
    # Fontconfig error: No writable cache directories
    export XDG_CACHE_HOME="$(mktemp -d)"

    cmake --build . -t install-doc
  '';

  preFixup = lib.optionalString withDoc ''
    # Remove ~100MB worth of junk
    rm -rf $doc/share/doc/Eigen3/{examples,snippets,special_examples,}/CMakeFiles
    find $doc -name "cmake_install.cmake" -delete
    find $doc -name "Makefile" -delete
    rm $doc/share/doc/Eigen3/html/eigen-doc.tgz
    # Ensure that all examples have source file + executable + example output
    cp ../doc/examples/*.cpp $doc/share/doc/Eigen3/examples
  '';

  # tests are super long and mostly flaky
  doCheck = false;

  passthru = {
    updateScript = nix-update-script { };
    tests = {
      pkg-config = testers.hasPkgConfigModules {
        package = finalAttrs.finalPackage;
      };
      cmake-config = testers.hasCmakeConfigModules {
        package = finalAttrs.finalPackage;
      };
    };
  };

  __structuredAttrs = true;

  meta = {
    homepage = "https://libeigen.gitlab.io/";
    description = "C++ template library for linear algebra: vectors, matrices, and related algorithms";
    changelog = "https://gitlab.com/libeigen/eigen/-/blob/${finalAttrs.src.tag}/CHANGELOG.md";
    license = lib.licenses.lgpl3Plus;
    maintainers = with lib.maintainers; [
      nim65s
      pbsds
      raskin
    ];
    platforms = lib.platforms.unix;
    pkgConfigModules = [ "eigen3" ];
    cmakeConfigModules = [ "Eigen3" ];
  };
})
