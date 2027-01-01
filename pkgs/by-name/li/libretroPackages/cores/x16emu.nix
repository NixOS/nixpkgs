{
  lib,
  fetchFromGitHub,
  mkLibretroCore,
}:
mkLibretroCore (finalAttrs: {
  core = "x16emu";
  version = "0-unstable-2026-12-23";

  src = fetchFromGitHub {
    owner = "WizzardSK";
    repo = "x16emu-libretro";
    rev = "9b492982f078cf3a16583380b485616e953d3ca6";
    hash = "sha256-7ZhsvFTjlpnp+2hNYUCdGkkDL6EXYZOrfKSEAu2q1Hk=";
  };

  # Use the deployment target of nixpkgs
  postPatch = ''
    substituteInPlace Makefile.libretro \
      --replace-fail '-mmacosx-version-min=10.13' ""
  '';

  makeFlags = [ "GIT_REV=${builtins.substring 0 7 finalAttrs.src.rev}" ];

  meta = {
    description = "Port of x16emu to libretro";
    homepage = "https://github.com/WizzardSK/x16emu-libretro";
    license = with lib.licenses; [
      bsd2
      bsd3 # ymfm
      mit # miniz
    ];
  };
})
