{
  lib,
  stdenv,
  fetchFromGitHub,
  autoreconfHook,
  curl,
  testers,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "libnxml";
  version = "0.18.6";

  __structuredAttrs = true;
  strictDeps = true;

  src = fetchFromGitHub {
    owner = "bakulf";
    repo = "libnxml";
    tag = finalAttrs.version;
    hash = "sha256-PbTTnCS4QnBBVmdri3cIxYl0CVdXM7hImA14P6r5a1k=";
  };

  nativeBuildInputs = [ autoreconfHook ];
  buildInputs = [ curl ];

  passthru.tests.pkg-config = testers.hasPkgConfigModules {
    package = finalAttrs.finalPackage;
    versionCheck = true;
  };

  meta = {
    homepage = "https://github.com/bakulf/libnxml";
    description = "C library for parsing, writing and creating XML 1.0 and 1.1 files or streams";
    license = lib.licenses.lgpl2;
    platforms = lib.platforms.all;
    maintainers = with lib.maintainers; [ sigmanificient ];
    pkgConfigModules = [ "nxml" ];
  };
})
