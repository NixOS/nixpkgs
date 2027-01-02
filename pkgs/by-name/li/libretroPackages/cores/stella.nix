{
  lib,
  stdenv,
  darwinMinVersionHook,
  fetchFromGitHub,
  mkLibretroCore,
}:
mkLibretroCore {
  core = "stella";
  version = "0-unstable-2026-12-31";

  src = fetchFromGitHub {
    owner = "stella-emu";
    repo = "stella";
    rev = "564f3344f47b258c16567201e007b9b7bf9764e0";
    hash = "sha256-2E4hmGbdbgMclFpCW8kVWqqprsYa+0JfK0QsZ6SIovs=";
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
