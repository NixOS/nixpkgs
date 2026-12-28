{
  lib,
  stdenv,
  fetchFromGitHub,
  fetchpatch,
  cmake,
  eigen,
  gtest,
  nlohmann_json,
  nix-update-script,
  testers,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "ale";
  version = "2.0.0";

  src = fetchFromGitHub {
    owner = "DOI-USGS";
    repo = "ale";
    tag = finalAttrs.version;
    hash = "sha256-YbOrsAjoOpUkSCctY5z3CYLPxOxuvngTF7VwMFpAAmE=";
  };

  __structuredAttrs = true;
  strictDeps = true;

  # Both merged after 1.3.0; drop with the next release.
  patches = [
  ];

  postPatch = ''
    cat > cmake/gtest.cmake <<EOF
    find_package(GTest REQUIRED)
    add_library(gtest ALIAS GTest::gtest)
    add_library(gmock ALIAS GTest::gmock)
    EOF
  '';

  nativeBuildInputs = [ cmake ];

  buildInputs = [ eigen ];

  propagatedBuildInputs = [ nlohmann_json ];

  checkInputs = [ gtest ];

  cmakeFlags = [
    # ale::load() needs the Python ale module.
    (lib.cmakeBool "ALE_BUILD_LOAD" false)
    (lib.cmakeBool "ALE_BUILD_DOCS" false)
    (lib.cmakeBool "ALE_BUILD_TESTS" finalAttrs.finalPackage.doCheck)
  ];

  doCheck = true;

  passthru = {
    tests.cmake-config = testers.hasCmakeConfigModules {
      package = finalAttrs.finalPackage;
    };
    updateScript = nix-update-script { };
  };

  meta = {
    description = "Abstraction Layer for Ephemerides: position and rotation interpolation for planetary sensor models";
    homepage = "https://github.com/DOI-USGS/ale";
    changelog = "https://github.com/DOI-USGS/ale/blob/${finalAttrs.src.tag}/CHANGELOG.md";
    license = lib.licenses.cc0;
    maintainers = with lib.maintainers; [ arunoruto ];
    platforms = lib.platforms.unix;
    cmakeConfigModules = [ "ale" ];
  };
})
