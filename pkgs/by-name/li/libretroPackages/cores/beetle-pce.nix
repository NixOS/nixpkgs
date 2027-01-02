{
  lib,
  fetchFromGitHub,
  mkLibretroCore,
}:
mkLibretroCore {
  core = "mednafen-pce";
  version = "0-unstable-2026-12-27";

  src = fetchFromGitHub {
    owner = "libretro";
    repo = "beetle-pce-libretro";
    rev = "9d29fc8ba166da895ea883bf70eba8cfc9b759d1";
    hash = "sha256-llDwFGOSAZ1AmZF/r6RMZuwaTLhf7aeamQNpNUXApkM=";
  };

  # Use the deployment target of nixpkgs
  postPatch = ''
    substituteInPlace Makefile \
      --replace-fail '-mmacosx-version-min=10.7' ""
  '';

  makefile = "Makefile";

  # The bundled zlib defines fdopen to NULL on darwin
  env.NIX_CFLAGS_COMPILE = "-Dfdopen=fdopen";

  meta = {
    description = "Port of Mednafen's PC Engine core to libretro";
    homepage = "https://github.com/libretro/beetle-pce-libretro";
    license = lib.licenses.gpl2Only;
  };
}
