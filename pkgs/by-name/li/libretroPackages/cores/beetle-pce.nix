{
  lib,
  fetchFromGitHub,
  mkLibretroCore,
}:
mkLibretroCore {
  core = "mednafen-pce";
  version = "0-unstable-2026-11-22";

  src = fetchFromGitHub {
    owner = "libretro";
    repo = "beetle-pce-libretro";
    rev = "974fe085a9842be2069afc95beaf469a90e9ae44";
    hash = "sha256-rlfs4xbIAnq0aXLaBAE4x1M2OUVv19Y4jF4JZOjvqv4=";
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
