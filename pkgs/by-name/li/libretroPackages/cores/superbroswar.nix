{
  lib,
  fetchFromGitHub,
  mkLibretroCore,
}:
mkLibretroCore {
  core = "superbroswar";
  version = "0-unstable-2026-09-01";

  src = fetchFromGitHub {
    owner = "libretro";
    repo = "superbroswar-libretro";
    rev = "7f94e03163e1641ecd2a5703eb9ca7e1312b5e8d";
    hash = "sha256-/pSILu0Er0LitM1h37fgn4tlqJNyjh81YNxRD4qwiLY=";
    fetchSubmodules = true;
  };

  # fp.h is a header of the classic Mac OS
  postPatch = ''
    substituteInPlace dependencies/libpng/pngpriv.h \
      --replace-fail "defined(__SC__) || defined(TARGET_OS_MAC)" "defined(__SC__)"
  '';

  # The bundled zlib defines fdopen to NULL on darwin
  env.NIX_CFLAGS_COMPILE = "-Dfdopen=fdopen";

  meta = {
    description = "Port of Super Mario War to libretro";
    homepage = "https://github.com/libretro/superbroswar-libretro";
    license = lib.licenses.gpl2Plus;
  };
}
