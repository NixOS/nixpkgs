{
  lib,
  fetchFromGitHub,
  mkLibretroCore,
}:
mkLibretroCore {
  core = "px68k";
  version = "0-unstable-2026-12-09";

  src = fetchFromGitHub {
    owner = "libretro";
    repo = "px68k-libretro";
    rev = "d61c37ba7d744137642d0f871fd2296ac3337527";
    hash = "sha256-kzBvgMf+OmdzlXB/WyKlnK7bkJLyN3NVSabf4xxzp+8=";
  };

  # Use the deployment target of nixpkgs
  postPatch = ''
    substituteInPlace Makefile.libretro \
      --replace-fail '-mmacosx-version-min=10.7' ""
  '';

  meta = {
    description = "Port of PX68K to libretro (Sharp X68000)";
    homepage = "https://github.com/libretro/px68k-libretro";
    # GPL-2.0 with fmgen, non-commercial clause
    license = lib.licenses.unfreeRedistributable;
  };
}
