{
  cmake,
  fetchFromGitHub,
  glibcLocales,
  lib,
  meson,
  ninja,
  nix-update-script,
  pkg-config,
  stdenv,
  testers,
  buildExamples ? false,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "tomlplusplus";
  version = "3.5.3";

  strictDeps = true;
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "marzer";
    repo = "tomlplusplus";
    tag = "v${finalAttrs.version}";
    hash = "sha256-kGHGDiYEHq9CmekZv8XniIR91yOwiNUXk3Ag10VDSLk=";
  };

  nativeBuildInputs = [
    meson
    cmake
    ninja
    pkg-config
  ];

  nativeCheckInputs = lib.optionals stdenv.hostPlatform.isGnu [
    glibcLocales
  ];

  mesonFlags = [
    (lib.mesonBool "build_examples" buildExamples)
    (lib.mesonBool "build_lib" true) # build_tests and build_examples already imply build_lib
    (lib.mesonBool "build_tests" finalAttrs.finalPackage.doCheck)
  ];

  # locale tests seem to only work with glibc
  # darwin also fails the following:
  # libc++abi: terminating due to uncaught exception of type std::runtime_error: collate_byname<char>::collate_byname failed to construct for
  doCheck = stdenv.hostPlatform.isGnu;

  passthru = {
    updateScript = nix-update-script { };
    tests.pkg-config = testers.hasPkgConfigModules {
      package = finalAttrs.finalPackage;
    };
  };

  meta = {
    homepage = "https://github.com/marzer/tomlplusplus";
    description = "Header-only TOML config file parser and serializer for C++17";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ Scrumplex ];
    pkgConfigModules = [ "tomlplusplus" ];
    platforms = lib.platforms.unix;
  };
})
