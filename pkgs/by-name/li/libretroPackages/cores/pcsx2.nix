{
  lib,
  stdenv,
  fetchFromGitHub,
  mkLibretroCore,
}:
mkLibretroCore (finalAttrs: {
  core = "pcsx2";
  version = "0-unstable-2026-12-26";

  src = fetchFromGitHub {
    owner = "libretro";
    repo = "parallel-ps2";
    rev = "a28c11eaa79e4a25cc7d593d1af1c4c96d698007";
    hash = "sha256-LDEWove5SkgwUIjnqiwVOXI0vaAlvygorKEn9O3iQVE=";
  };

  makefile = "Makefile";

  makeFlags = [
    "GIT_VERSION=${builtins.substring 0 7 finalAttrs.src.rev}"
  ]
  # Upstream uses `uname -p`, which prints "unknown" in our builds
  ++ lib.optional stdenv.hostPlatform.isx86_64 "IS_X86=1";

  meta = {
    description = "Port of PCSX2 to libretro (ParaLLEl PS2)";
    homepage = "https://github.com/libretro/parallel-ps2";
    license = lib.licenses.gpl3Plus;
    platforms = [
      "aarch64-darwin"
      "aarch64-linux"
      "x86_64-linux"
    ];
  };
})
