{
  lib,
  fetchzip,
  mkProtonBinDerivation,
  proton-bin-update-script,
}:

mkProtonBinDerivation (finalAttrs: {
  pname = "proton-wineland-wow64-bin";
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

  steamDisplayName = "Proton-Wineland-wow64";

  variants = {
    x86_64-linux = {
      src = fetchzip {
        url = "https://github.com/nanomatters/proton-salkim/releases/download/wineland-${finalAttrs.version}/proton-wineland-${finalAttrs.version}-x86_64_wow64.tar.xz";
<<<<<<< HEAD
<<<<<<< HEAD
        hash = "sha256-60Y5A3cx0pAjq+XGvklw9GM2WFM8FU2HPvrwUCc/utM=";
=======
<<<<<<< HEAD
        hash = "sha256-60Y5A3cx0pAjq+XGvklw9GM2WFM8FU2HPvrwUCc/utM=";
=======
        hash = "sha256-ZZJQa2/XxUZvMWBRRITtSvbdLk40tA6MhiENRaGU9Do=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
        hash = "sha256-ZZJQa2/XxUZvMWBRRITtSvbdLk40tA6MhiENRaGU9Do=";
=======
        hash = "sha256-60Y5A3cx0pAjq+XGvklw9GM2WFM8FU2HPvrwUCc/utM=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
      };

      toolName = "proton-wineland-${finalAttrs.version}-x86_64_wow64";
    };
  };

  passthru.updateScript = proton-bin-update-script {
    latestVersionCommand = ''
      curl -fsSL ''${GITHUB_TOKEN:+-u ":$GITHUB_TOKEN"} "https://api.github.com/repos/nanomatters/proton-salkim/releases" \
        | jq -er 'map(select(.prerelease == false and (.tag_name | test("^wineland-[0-9]")))) | .[0].tag_name | ltrimstr("wineland-")'
    '';
  };

  meta = {
    description = "Proton distribution with native Wayland support, built with Wine's WoW64 mode";
    longDescription = ''
      Proton Wineland, part of the Salkim project, is a fork of Proton-CachyOS.
      This build runs 32-bit Windows programs through Wine's WoW64 mode instead of 32-bit Linux libraries.

      This is intended for use in the `programs.steam.extraCompatPackages` option only.
    '';
    homepage = "https://github.com/nanomatters/proton-salkim";
    changelog = "https://github.com/nanomatters/proton-salkim/releases/tag/wineland-${finalAttrs.version}";
    license = lib.licenses.bsd3;
    maintainers = with lib.maintainers; [ keenanweaver ];
  };
})
