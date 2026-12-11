{
  lib,
  fetchFromGitHub,
  mkYaziPlugin,
}:
mkYaziPlugin {
  pname = "starship.yazi";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "0-unstable-2026-08-17";
=======
<<<<<<< HEAD
  version = "0-unstable-2026-08-17";
=======
  version = "0-unstable-2026-12-13";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "0-unstable-2026-12-13";
=======
  version = "0-unstable-2026-08-17";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  src = fetchFromGitHub {
    owner = "Rolv-Apneseth";
    repo = "starship.yazi";
<<<<<<< HEAD
<<<<<<< HEAD
    rev = "ea92cf49380466f07231c952b409831e6afd2156";
    hash = "sha256-Jvoc/7YaOOppu8K2lJaVgiuBIyanRHHjEA6ZvnrFtiQ=";
=======
<<<<<<< HEAD
    rev = "ea92cf49380466f07231c952b409831e6afd2156";
    hash = "sha256-Jvoc/7YaOOppu8K2lJaVgiuBIyanRHHjEA6ZvnrFtiQ=";
=======
    rev = "db3526e0b8b104f9278036ceb285211fc7642720";
    hash = "sha256-PAcRqv3yiLsTgGYCG6tGYiq+l3HjT8vSKTn1ntDed0Y=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    rev = "db3526e0b8b104f9278036ceb285211fc7642720";
    hash = "sha256-PAcRqv3yiLsTgGYCG6tGYiq+l3HjT8vSKTn1ntDed0Y=";
=======
    rev = "ea92cf49380466f07231c952b409831e6afd2156";
    hash = "sha256-Jvoc/7YaOOppu8K2lJaVgiuBIyanRHHjEA6ZvnrFtiQ=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  meta = {
    description = "Starship prompt plugin for yazi";
    homepage = "https://github.com/Rolv-Apneseth/starship.yazi";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ khaneliman ];
  };
}
