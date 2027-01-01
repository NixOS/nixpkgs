{
  lib,
  fetchzip,
  mkProtonBinDerivation,
  proton-bin-update-script,
}:

mkProtonBinDerivation (finalAttrs: {
  pname = "proton-wineland-bin";
  version = "11.0-20261231";

  steamDisplayName = "Proton-Wineland";

  variants = {
    x86_64-linux = {
      src = fetchzip {
        url = "https://github.com/nanomatters/proton-salkim/releases/download/wineland-${finalAttrs.version}/proton-wineland-${finalAttrs.version}-x86_64.tar.xz";
        hash = "sha256-8uh00EIN8fiExyx8sXuE1XnJCZJ5u81BHVc/c9xKkjs=";
      };

      toolName = "proton-wineland-${finalAttrs.version}-x86_64";
    };
  };

  passthru.updateScript = proton-bin-update-script {
    extraAttrs = [
      "proton-wineland-v3-bin"
      "proton-wineland-wow64-bin"
    ];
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
