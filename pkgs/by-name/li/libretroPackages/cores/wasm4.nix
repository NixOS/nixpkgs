{
  lib,
  cmake,
  fetchFromGitHub,
  mkLibretroCore,
}:
mkLibretroCore (finalAttrs: {
  core = "wasm4";
  version = "0-unstable-2026-12-26";

  src = fetchFromGitHub {
    owner = "aduros";
    repo = "wasm4";
    rev = "912008e790966f6302c95e352f465b602c5c6fd5";
    hash = "sha256-IhVmVs0ArgbNCLOUcl3/jA/ri991eKtCjz+Zg2lW5aI=";
    fetchSubmodules = true;
  };

  sourceRoot = "${finalAttrs.src.name}/runtimes/native";

  # Otherwise read with git rev-parse, the core reports "unknown"
  postPatch = ''
    substituteInPlace CMakeLists.txt \
      --replace-fail '"unknown"' '"${lib.substring 0 7 finalAttrs.src.rev}"'
  '';

  extraNativeBuildInputs = [ cmake ];
  makefile = "Makefile";
  cmakeFlags = [ (lib.cmakeBool "LIBRETRO" true) ];

  meta = {
    description = "WASM-4 fantasy console core for libretro";
    homepage = "https://github.com/aduros/wasm4";
    license = with lib.licenses; [
      isc
      mit # wasm3
    ];
  };
})
