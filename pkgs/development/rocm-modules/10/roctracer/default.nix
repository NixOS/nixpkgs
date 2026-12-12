{
  lib,
  stdenv,
  fetchFromGitHub,
  rocmUpdateScript,
  cmake,
  clr,
  libxml2,
  doxygen,
  graphviz,
  gcc-unwrapped,
  libbacktrace,
  rocm-runtime,
  python3Packages,
  llvm,
  buildDocs ? false, # Nothing seems to be generated, so not making the output
  buildTests ? false,
  # for test
  roctracer,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "roctracer";
  version = "10.0";

  outputs = [
    "out"
  ]
  ++ lib.optionals buildDocs [
    "doc"
  ]
  ++ lib.optionals buildTests [
    "test"
  ];

  src = fetchFromGitHub {
    owner = "ROCm";
    repo = "rocm-systems";
    tag = "therock-${finalAttrs.version}";
    sparseCheckout = [
      "projects/roctracer"
      "shared"
    ];
    hash = "sha256-+2PWQW3EKy2jgjD00ha1nxmvoy0DnOL3ykx33JOYg8E=";
  };
  sourceRoot = "${finalAttrs.src.name}/projects/roctracer";

  nativeBuildInputs = [
    cmake
    clr
  ]
  ++ lib.optionals buildDocs [
    doxygen
    graphviz
  ];

  buildInputs = [
    libxml2
    libbacktrace
    python3Packages.python
    python3Packages.cppheaderparser
  ]
  ++ lib.optionals buildTests [
    llvm.clang-unwrapped
    llvm.llvm
  ];

  cmakeFlags = [
    "-DROCM_PATH=${clr}"
    # Manually define CMAKE_INSTALL_<DIR>
    # See: https://github.com/NixOS/nixpkgs/pull/197838
    "-DCMAKE_INSTALL_BINDIR=bin"
    "-DCMAKE_INSTALL_LIBDIR=lib"
    "-DCMAKE_INSTALL_INCLUDEDIR=include"
  ];

  env.NIX_CFLAGS_COMPILE = toString [
    # Needed with GCC 12
    "-Wno-error=array-bounds"
  ];

  postPatch = lib.optionalString (!buildTests) ''
    substituteInPlace CMakeLists.txt \
      --replace "add_subdirectory(test)" ""
  '';

  postInstall = lib.optionalString buildTests ''
    mkdir -p $test/bin
    mv $out/share/roctracer $test/bin
    find $test/bin/roctracer/test -maxdepth 1 -type f ! -name '*.py' -exec \
      patchelf --set-rpath $out/lib:${
        lib.makeLibraryPath (
          finalAttrs.buildInputs
          ++ [
            clr
            gcc-unwrapped.lib
            rocm-runtime
          ]
        )
      } {} +
    rmdir $out/share
  '';

  passthru.updateScript = rocmUpdateScript { inherit finalAttrs; };
  passthru.tests.roctracerTested = roctracer.override {
    buildTests = true;
    buildDocs = true;
  };

  meta = {
    description = "Tracer callback/activity library";
    homepage = "https://github.com/ROCm/rocm-systems/tree/develop/projects/roctracer";
    license = lib.licenses.mit; # mitx11
    teams = [ lib.teams.rocm ];
    platforms = lib.platforms.linux;
  };
})
