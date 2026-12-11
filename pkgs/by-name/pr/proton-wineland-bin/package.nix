{
  lib,
  fetchzip,
  mkProtonBinDerivation,
  proton-bin-update-script,
}:

mkProtonBinDerivation (finalAttrs: {
  pname = "proton-wineland-bin";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "11.0-20261202";
=======
<<<<<<< HEAD
  version = "11.0-20261202";
=======
  version = "11.0-20261211-hf1";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "11.0-20261211-hf1";
=======
  version = "11.0-20261202";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  steamDisplayName = "Proton-Wineland";

  variants = {
    x86_64-linux = {
      src = fetchzip {
        url = "https://github.com/nanomatters/proton-salkim/releases/download/wineland-${finalAttrs.version}/proton-wineland-${finalAttrs.version}-x86_64.tar.xz";
<<<<<<< HEAD
<<<<<<< HEAD
        hash = "sha256-M0up0Ubc2tazuGRKIU9b65H0sRsUYqODvHksu8hYU1s=";
=======
<<<<<<< HEAD
        hash = "sha256-M0up0Ubc2tazuGRKIU9b65H0sRsUYqODvHksu8hYU1s=";
=======
        hash = "sha256-l7YCHLLmiym+VlLHQoY0+QA2vNnaZHUFg/E6BqPIzx8=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
        hash = "sha256-l7YCHLLmiym+VlLHQoY0+QA2vNnaZHUFg/E6BqPIzx8=";
=======
        hash = "sha256-M0up0Ubc2tazuGRKIU9b65H0sRsUYqODvHksu8hYU1s=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
      };

      toolName = "proton-wineland-${finalAttrs.version}-x86_64";
    };
  };

  passthru.updateScript = proton-bin-update-script {
    latestVersionCommand = ''
      curl -fsSL ''${GITHUB_TOKEN:+-u ":$GITHUB_TOKEN"} "https://api.github.com/repos/nanomatters/proton-salkim/releases" \
        | jq -er 'map(select(.prerelease == false and (.tag_name | test("^wineland-[0-9]")))) | .[0].tag_name | ltrimstr("wineland-")'
    '';
  };

  meta = {
    description = "Proton distribution with native Wayland support and fixes across Wine, DXVK, VKD3D-Proton and Mesa";
    longDescription = ''
      Proton Wineland, part of the Salkim project, is a fork of Proton-CachyOS.

      This is intended for use in the `programs.steam.extraCompatPackages` option only.
    '';
    homepage = "https://github.com/nanomatters/proton-salkim";
    changelog = "https://github.com/nanomatters/proton-salkim/releases/tag/wineland-${finalAttrs.version}";
    license = lib.licenses.bsd3;
    maintainers = with lib.maintainers; [ keenanweaver ];
  };
})
