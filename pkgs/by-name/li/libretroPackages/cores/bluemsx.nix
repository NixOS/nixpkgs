{
  lib,
  fetchFromGitHub,
  mkLibretroCore,
}:
mkLibretroCore {
  core = "bluemsx";
  version = "0-unstable-2026-11-25";

  src = fetchFromGitHub {
    owner = "libretro";
    repo = "bluemsx-libretro";
    rev = "75de53a3c851e1e951f09add6b59314cdf06b46b";
    hash = "sha256-i2BMqa4jl4KZLBiaKJKVu1QAh9AgAWvp1t9h+k4+dmA=";
  };

  # get_crc_table() returns a table of z_crc_t, not of unsigned long
  postPatch = ''
    substituteInPlace Src/Unzip/{crypt.h,unzip.c,zip.c} \
      --replace-fail "const unsigned long* pcrc_32_tab" "const z_crc_t* pcrc_32_tab"
    substituteInPlace Src/Unzip/crypt.h \
      --replace-fail "const unsigned long *pcrc_32_tab" "const z_crc_t *pcrc_32_tab"
  '';

  env.NIX_CFLAGS_COMPILE = toString [
    # The bundled zlib defines fdopen to NULL on darwin
    "-Dfdopen=fdopen"
    "-Wno-error=incompatible-pointer-types"
  ];

  meta = {
    description = "Port of BlueMSX to libretro";
    homepage = "https://github.com/libretro/blueMSX-libretro";
    license = lib.licenses.gpl2Only;
  };
}
