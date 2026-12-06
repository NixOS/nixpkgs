{
  fetchFromGitHub,
  lib,
  stdenv,
  autoreconfHook,
  testers,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "dotconf";
  version = "1.4.1";

  src = fetchFromGitHub {
    owner = "williamh";
    repo = "dotconf";
    tag = "v${finalAttrs.version}";
    hash = "sha256-6Du26Ffz08DLGg6uIiPi8Sgjf691MM2kn0qXe3oFeTw=";
  };

  nativeBuildInputs = [ autoreconfHook ];

  strictDeps = true;
  __structuredAttrs = true;

  passthru.tests.pkg-config = testers.testMetaPkgConfig finalAttrs.finalPackage;

  meta = {
    description = "Configuration parser library";
    maintainers = with lib.maintainers; [ pSub ];
    homepage = "https://github.com/williamh/dotconf";
    license = lib.licenses.lgpl21Plus;
    platforms = with lib.platforms; unix;
    pkgConfigModules = [ "dotconf" ];
  };
})
