{
  lib,
  fetchFromGitHub,
  mkLibretroCore,
  nix-update-script,
}:
mkLibretroCore (finalAttrs: {
  core = "chailove";
  version = "2.2.0";

  src = fetchFromGitHub {
    owner = "libretro";
    repo = "ChaiLove";
    tag = "v${finalAttrs.version}";
    hash = "sha256-NZLDZyROlIHUw1vsXpMnc7DoXantRfzoOiRkGLd6N1U=";
    fetchSubmodules = true;
  };

  makefile = "Makefile";

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "ChaiScript game framework for libretro";
    homepage = "https://github.com/libretro/ChaiLove";
    changelog = "https://github.com/libretro/ChaiLove/releases/tag/v${finalAttrs.version}";
    license = with lib.licenses; [
      bsd3 # ChaiScript
      isc # TinySHA1
      mit
      zlib # PhysFS, pntr
    ];
  };
})
