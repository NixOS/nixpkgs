{
  lib,
  stdenv,
  fetchFromGitHub,
  gettext,
  autoreconfHook,
  libiconv,
  testers,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "wavpack";
  version = "5.9.0";

  enableParallelBuilding = true;

  nativeBuildInputs = [
    autoreconfHook
    gettext
  ];
  buildInputs = [ libiconv ];

  src = fetchFromGitHub {
    owner = "dbry";
    repo = "WavPack";
    tag = finalAttrs.version;
    hash = "sha256-bG2RGYoJyNX2NObccA3TF1O0Lj/R531hlm/CiNCOCmM=";
  };

  outputs = [
    "out"
    "dev"
    "doc"
    "man"
  ];

  strictDeps = true;
  __structuredAttrs = true;

  passthru.tests.pkg-config = testers.testMetaPkgConfig finalAttrs.finalPackage;

  meta = {
    description = "Hybrid audio compression format";
    homepage = "https://www.wavpack.com/";
    changelog = "https://github.com/dbry/WavPack/releases/tag/${finalAttrs.version}";
    license = lib.licenses.bsd3;
    platforms = lib.platforms.unix;
    maintainers = [ ];
    pkgConfigModules = [ "wavpack" ];
  };
})
