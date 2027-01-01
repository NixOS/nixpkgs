{
  lib,
  fetchzip,
  mkProtonBinDerivation,
}:

mkProtonBinDerivation (finalAttrs: {
  pname = "proton-wineland-v3-bin";
  # nixpkgs-update: no auto update
  version = "11.0-20261231";

  steamDisplayName = "Proton-Wineland-v3";

  variants = {
    x86_64-linux = {
      src = fetchzip {
        url = "https://github.com/nanomatters/proton-salkim/releases/download/wineland-${finalAttrs.version}/proton-wineland-${finalAttrs.version}-x86_64_v3.tar.xz";
        hash = "sha256-eX9hzDexfWy0yv7sydXKia6k+KNEGnc5JgBh3+Pmy8M=";
      };

      toolName = "proton-wineland-${finalAttrs.version}-x86_64_v3";
    };
  };

  meta = {
    description = "Proton distribution with native Wayland support, built for x86-64-v3 processors";
    longDescription = ''
      Proton Wineland, part of the Salkim project, is a fork of Proton-CachyOS.
      This build requires an x86-64-v3 processor, which supports AVX2.

      This is intended for use in the `programs.steam.extraCompatPackages` option only.
    '';
    homepage = "https://github.com/nanomatters/proton-salkim";
    changelog = "https://github.com/nanomatters/proton-salkim/releases/tag/wineland-${finalAttrs.version}";
    license = lib.licenses.bsd3;
    maintainers = with lib.maintainers; [ keenanweaver ];
  };
})
