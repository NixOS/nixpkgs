{
  lib,
  fetchFromGitHub,
  mkYaziPlugin,
  jdupes,
  bash,
}:
mkYaziPlugin {
  pname = "dupes.yazi";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "0-unstable-2026-01-29";
=======
<<<<<<< HEAD
  version = "0-unstable-2026-01-29";
=======
  version = "0.2.2";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "0.2.2";
=======
  version = "0-unstable-2026-01-29";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  src = fetchFromGitHub {
    owner = "mshnwq";
    repo = "dupes.yazi";
<<<<<<< HEAD
<<<<<<< HEAD
    rev = "1edf7a406410d5d18b4fbda7b3540e35ab3ad5d6";
    hash = "sha256-7x8N1heASHlYaLzzzdO4jm6IrTgqFbybp+I9EdF7c3M=";
=======
<<<<<<< HEAD
    rev = "1edf7a406410d5d18b4fbda7b3540e35ab3ad5d6";
    hash = "sha256-7x8N1heASHlYaLzzzdO4jm6IrTgqFbybp+I9EdF7c3M=";
=======
    tag = "v0.2.2";
    hash = "sha256-0XJUQ3O68vQIWauRctlnbhM3YEbY1fyih6WYDCk8rjw=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    tag = "v0.2.2";
    hash = "sha256-0XJUQ3O68vQIWauRctlnbhM3YEbY1fyih6WYDCk8rjw=";
=======
    rev = "1edf7a406410d5d18b4fbda7b3540e35ab3ad5d6";
    hash = "sha256-7x8N1heASHlYaLzzzdO4jm6IrTgqFbybp+I9EdF7c3M=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  postPatch = ''
    substituteInPlace main.lua --replace-fail \
      'set_state("cmdline", "jdupes")' \
      'set_state("cmdline", "${lib.getExe jdupes}")'
    substituteInPlace main.lua --replace-fail \
      'set_state("shell", "bash")' \
      'set_state("shell", "${lib.getExe bash}")'
  '';

  meta = {
    description = "Duplicate files plugin for Yazi";
    homepage = "https://github.com/Mshnwq/dupes.yazi";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ mshnwq ];
  };
}
