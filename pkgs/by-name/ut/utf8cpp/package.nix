{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  testers,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "utf8cpp";
  version = "5.0.1";

  src = fetchFromGitHub {
    owner = "nemtrif";
    repo = "utfcpp";
    tag = "v${finalAttrs.version}";
    hash = "sha256-Ot19wW+8B3G5+2BmG3T6ET7uaCkV5+FFwatPt5gUXkE=";
  };

  nativeBuildInputs = [ cmake ];

  cmakeFlags = [
    (lib.cmakeBool "UTF8CPP_ENABLE_TESTS" true)
  ];
  doCheck = true;

  strictDeps = true;
  __structuredAttrs = true;

  passthru.tests.cmake-config = testers.hasCmakeConfigModules {
    package = finalAttrs.finalPackage;
  };

  meta = {
    homepage = "https://github.com/nemtrif/utfcpp";
    changelog = "https://github.com/nemtrif/utfcpp/releases/tag/v${finalAttrs.version}";
    description = "UTF-8 with C++ in a Portable Way";
    license = lib.licenses.boost;
    maintainers = with lib.maintainers; [
      jobojeha
      doronbehar
    ];
    platforms = lib.platforms.all;
    cmakeConfigModules = [ "utf8cpp" ];
  };
})
