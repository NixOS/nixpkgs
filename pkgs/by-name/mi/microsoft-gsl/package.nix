{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  gtest,
  pkg-config,
  testers,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "microsoft-gsl";
  version = "4.2.2";

  strictDeps = true;
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "Microsoft";
    repo = "GSL";
    tag = "v${finalAttrs.version}";
    hash = "sha256-nWPjUPDx6Wp2BkREkZV+Nr9AUeUzpKlQ5c1CPp2Ks+M=";
  };

  nativeBuildInputs = [
    cmake
    pkg-config
  ];

  cmakeFlags = [
    (lib.cmakeBool "GSL_TEST" finalAttrs.finalPackage.doCheck)
  ];

  # C++17 required by latest gtest
  env.NIX_CFLAGS_COMPILE = toString (
    [ "-std=c++17" ]
    # upstream tests use -Weverything -Werror
    ++ lib.optionals stdenv.cc.isClang [ "-Wno-error" ]
  );

  doCheck = true;

  checkInputs = [ gtest ];

  passthru.tests.cmake-config = testers.hasCmakeConfigModules {
    package = finalAttrs.finalPackage;
  };

  meta = {
    description = "C++ Core Guideline support library";
    longDescription = ''
      The Guideline Support Library (GSL) contains functions and types that are suggested for
      use by the C++ Core Guidelines maintained by the Standard C++ Foundation.
      This package contains Microsoft's implementation of GSL.
    '';
    homepage = "https://github.com/Microsoft/GSL";
    license = lib.licenses.mit;
    platforms = lib.platforms.all;
    maintainers = with lib.maintainers; [ thoughtpolice ];
    cmakeConfigModules = [ "Microsoft.GSL" ];
  };
})
