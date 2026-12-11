{
  lib,
  stdenvNoCC,
  fetchFromGitHub,
  unstableGitUpdater,
}:
stdenvNoCC.mkDerivation {
  pname = "oh-my-rime";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "0-unstable-2026-11-29";
=======
<<<<<<< HEAD
  version = "0-unstable-2026-11-29";
=======
  version = "0-unstable-2026-12-13";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "0-unstable-2026-12-13";
=======
  version = "0-unstable-2026-11-29";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  src = fetchFromGitHub {
    owner = "Mintimate";
    repo = "oh-my-rime";
<<<<<<< HEAD
<<<<<<< HEAD
    rev = "f71b73bf45473920250de715b2d082eca554c7ec";
    hash = "sha256-mZifGT+UM2x6+TqsRFSLPPDSCNWh3wQU3FRRtH+d/kQ=";
=======
<<<<<<< HEAD
    rev = "f71b73bf45473920250de715b2d082eca554c7ec";
    hash = "sha256-mZifGT+UM2x6+TqsRFSLPPDSCNWh3wQU3FRRtH+d/kQ=";
=======
    rev = "20ec4fd92763810ded748cc2a0d1af6bb4b77c2a";
    hash = "sha256-+eDPlzHTrg0V788TRst7ySscQ3klMiM6g6fyWE9filE=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    rev = "20ec4fd92763810ded748cc2a0d1af6bb4b77c2a";
    hash = "sha256-+eDPlzHTrg0V788TRst7ySscQ3klMiM6g6fyWE9filE=";
=======
    rev = "f71b73bf45473920250de715b2d082eca554c7ec";
    hash = "sha256-mZifGT+UM2x6+TqsRFSLPPDSCNWh3wQU3FRRtH+d/kQ=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  installPhase = # bash
    ''
      runHook preInstall

      rm -rf README*.md .git* .ide plum preview .cnb.yml demo.webp LICENSE

      mv default.yaml oh_my_rime_suggested_default.yaml

      mkdir -p $out/share
      cp -r . $out/share/rime-data

      runHook postInstall
    '';

  passthru.updateScript = unstableGitUpdater { hardcodeZeroVersion = true; };

  strictDeps = true;
  __structuredAttrs = true;

  meta = {
    description = "Rime configuration template with multiple Chinese input schemas";
    longDescription = ''
      Oh My Rime, also known as Mint Input Method, is a ready-to-use
      configuration template for Rime. It includes full and double pinyin,
      Terra Pinyin, and Wubi input schemas, along with dictionaries, Lua
      scripts, and themes.

      The upstream `default.yaml` is included as
      `oh_my_rime_suggested_default.yaml`. To enable it, add the following to
      your `default.custom.yaml`:

      ```yaml
      patch:
        __include: oh_my_rime_suggested_default:/
      ```
    '';
    homepage = "https://github.com/Mintimate/oh-my-rime";
    license = lib.licenses.gpl3Only;
    maintainers = with lib.maintainers; [ ulic-youthlic ];
  };
}
