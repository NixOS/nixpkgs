{
  lib,
  stdenv,
  darwinMinVersionHook,
  fetchFromGitHub,
  mkLibretroCore,
}:
mkLibretroCore {
  core = "stella";
  version = "0-unstable-2026-12-19";

  src = fetchFromGitHub {
    owner = "stella-emu";
    repo = "stella";
    rev = "64e84f89105bc86486ad4cab4039222b254e776d";
    hash = "sha256-CgWC+rcOLcgqJ1ru0PkYoawyf+8/sJfmTEqSrRAWbSE=";
  };

  # Use the target of nixpkgs
  postPatch = ''
    substituteInPlace src/os/libretro/Makefile \
      --replace-fail '-target x86_64-apple-macos10.13' ""
  '';

  extraBuildInputs = lib.optionals stdenv.hostPlatform.isDarwin [
    # Floating-point std::from_chars
    (darwinMinVersionHook "26.0")
  ];

  makefile = "Makefile";
  preBuild = "cd src/os/libretro";
  dontConfigure = true;

  meta = {
    description = "Port of Stella to libretro";
    homepage = "https://github.com/stella-emu/stella";
    license = lib.licenses.gpl2Only;
  };
}
