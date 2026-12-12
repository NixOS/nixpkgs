{
  lib,
  stdenv,
  fetchFromGitHub,
  testers,
  cmake,
  ninja,
  python3,
  nix-update-script,
  abseil-cpp_202601,
  curl,
  gtest,
  nlohmann_json,
  libpng,
  libxml2,
  libwebm,
  mbedtls,
  mimalloc,
  protobuf,
  zlib,
}:

let
  # abseil-cpp should be pinned to the branch used by upstream:
  # https://github.com/shaka-project/shaka-packager/tree/main/packager/third_party/abseil-cpp
  abseil-cpp' = abseil-cpp_202601.override {
    # shaka-packager is not yet compatible with C++20 because of changes to u8path/u8string
    # in std::filesystem
    cxxStandard = "17";
  };
  protobuf' = protobuf.override {
    abseil-cpp = abseil-cpp';
  };
  pythonEnv = python3.withPackages (ps: [
    # As we remove the vendored protobuf in our patch,
    # we must re-add it to the python package used for
    # pssh_box.py.
    ps.protobuf
  ]);
in
stdenv.mkDerivation (finalAttrs: {
  pname = "shaka-packager";
  version = "3.9.3";

  src = fetchFromGitHub {
    owner = "shaka-project";
    repo = "shaka-packager";
    tag = "v${finalAttrs.version}";
    hash = "sha256-jQ+xY4j/k3ucmKnRxvj0R5h+lWux1/AyZwKe1+XQXvk=";
  };

  strictDeps = true;
  __structuredAttrs = true;

  nativeBuildInputs = [
    cmake
    ninja
    pythonEnv # Build scripts and google.protobuf check
  ];

  buildInputs = [
    pythonEnv # Shebang of pssh-box.py
    abseil-cpp'
    curl
    gtest
    nlohmann_json
    libpng
    libxml2
    libwebm
    mbedtls
    mimalloc
    protobuf'
    zlib
  ];

  cmakeFlags = [
    "-DPACKAGER_VERSION=v${finalAttrs.version}-nixpkgs"
    "-DUSE_SYSTEM_DEPENDENCIES=ON"
    # Targets are selected below in ninjaFlags
    "-DCMAKE_SKIP_INSTALL_ALL_DEPENDENCY=ON"
  ];

  ninjaFlags = [
    "mpd_generator"
    "packager"
    "pssh_box_py"
  ];

  passthru = {
    updateScript = nix-update-script { };
    tests.version = testers.testVersion {
      package = finalAttrs.finalPackage;
      version = "v${finalAttrs.version}-nixpkgs-release";
    };
  };

  meta = {
    description = "Media packaging framework for VOD and Live DASH and HLS applications";
    homepage = "https://shaka-project.github.io/shaka-packager/html/";
    changelog = "https://github.com/shaka-project/shaka-packager/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.bsd3;
    mainProgram = "packager";
    maintainers = with lib.maintainers; [ niklaskorz ];
    platforms = lib.platforms.all;
  };
})
