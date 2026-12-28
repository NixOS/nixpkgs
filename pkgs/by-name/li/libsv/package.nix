{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  testers,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "libsv";
  version = "1.2.0";

  __structuredAttrs = true;
  strictDeps = true;

  src = fetchFromGitHub {
    owner = "uael";
    repo = "sv";
    tag = "v${lib.versions.majorMinor finalAttrs.version}";
    hash = "sha256-sc7WTRY8XTm5+J+zlS7tGa2f+2d7apj+XHyBafZXXeE=";
  };

  postPatch = ''
    substituteInPlace cmake/properties.cmake \
      --replace-fail "_MINOR 0)" "_MINOR 2)"
  '';

  nativeBuildInputs = [ cmake ];

  passthru.tests.pkg-config = testers.hasPkgConfigModules {
    package = finalAttrs.finalPackage;
    versionCheck = true;
  };

  meta = {
    description = "Public domain cross-platform semantic versioning in C99";
    homepage = "https://github.com/uael/sv";
    license = lib.licenses.unlicense;
    maintainers = [ lib.maintainers.sigmanificient ];
    platforms = lib.platforms.unix;
    pkgConfigModules = [ "libsv" ];
  };
})
