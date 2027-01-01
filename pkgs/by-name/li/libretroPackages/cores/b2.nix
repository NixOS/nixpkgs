{
  lib,
  stdenv,
  fetchFromGitHub,
  libuuid,
  mkLibretroCore,
}:
mkLibretroCore {
  core = "b2";
  version = "0-unstable-2026-12-12";

  src = fetchFromGitHub {
    owner = "zoltanvb";
    repo = "b2-libretro";
    rev = "13a9eb9d3c1edf84c0af79f009050a3a9a3a0a09";
    hash = "sha256-Cz8ZbVIaXygA0P6ArYBfK3GoR6wXMpURCDaXs9CMTt4=";
  };

  # Use the deployment target of nixpkgs
  postPatch = ''
    substituteInPlace src/libretro/Makefile \
      --replace-fail '-mmacosx-version-min=10.12' ""
  '';

  extraBuildInputs = lib.optionals stdenv.hostPlatform.isLinux [ libuuid ];

  makefile = "Makefile";
  preBuild = "cd src/libretro";

  meta = {
    description = "Port of b2 to libretro (BBC Micro)";
    homepage = "https://github.com/zoltanvb/b2-libretro";
    license = with lib.licenses; [
      gpl3Only
      unfreeRedistributable # built-in system ROMs
    ];
  };
}
