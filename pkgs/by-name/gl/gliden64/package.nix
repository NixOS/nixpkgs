{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  pkg-config,
  libGL,
  libx11,
  unstableGitUpdater,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "gliden64";
  version = "0-unstable-2026-10-11";

  src = fetchFromGitHub {
    owner = "gonetz";
    repo = "GLideN64";
    rev = "a04081ad6a966a9413bea63a55f502e0dc98bb18";
    hash = "sha256-LrXbigyLBS/8G7KAFFw/nWvVfusuayLfHV8OqAO6qvw=";
  };

  sourceRoot = "${finalAttrs.src.name}/src";

  strictDeps = true;
  __structuredAttrs = true;

  nativeBuildInputs = [
    cmake
    pkg-config
  ];

  buildInputs = [
    libGL
    libx11
  ];

  cmakeFlags = [
    (lib.cmakeBool "MUPENPLUSAPI" true)
    (lib.cmakeBool "NO_OSD" true)
    (lib.cmakeBool "NOHQ" true)
  ];

  passthru.updateScript = unstableGitUpdater {
    hardcodeZeroVersion = true;
  };

  meta = {
    description = "New generation, open-source graphics plugin for N64 emulators";
    homepage = "https://github.com/gonetz/GLideN64";
    license = lib.licenses.gpl2Only;
    maintainers = with lib.maintainers; [ chuangzhu ];
    platforms = lib.platforms.linux;
  };
})
