{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  expat,
  icu,
  inih,
  pkg-config,
  testers,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "liblcf";
  version = "0.8.2";

  # nixpkgs-update: no auto update
  __structuredAttrs = true;
  strictDeps = true;

  src = fetchFromGitHub {
    owner = "EasyRPG";
    repo = "liblcf";
    tag = finalAttrs.version;
    hash = "sha256-s0L590LWNY8kXkKSCzAjpxhfbi0qqEvpWikdKBTNUW4=";
  };

  outputs = [
    "out"
    "bin"
    "dev"
  ];

  nativeBuildInputs = [
    cmake
    pkg-config
  ];

  propagatedBuildInputs = [
    expat
    icu
    inih
  ];

  doCheck = stdenv.buildPlatform.canExecute stdenv.hostPlatform;

  passthru.tests.pkg-config = testers.hasPkgConfigModules { package = finalAttrs.finalPackage; };

  meta = {
    description = "Library to handle RPG Maker 2000/2003 and EasyRPG projects";
    homepage = "https://github.com/EasyRPG/liblcf";
    changelog = "https://github.com/EasyRPG/liblcf/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ keenanweaver ];
    platforms = lib.platforms.all;
    pkgConfigModules = [ "liblcf" ];
  };
})
