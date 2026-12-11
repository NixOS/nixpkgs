{
  lib,
  stdenv,
  fetchFromGitHub,
  installShellFiles,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "rasm";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "3.3.4";
=======
<<<<<<< HEAD
  version = "3.3.4";
=======
  version = "3.3.5";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "3.3.5";
=======
  version = "3.3.4";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  __structuredAttrs = true;
  strictDeps = true;

  src = fetchFromGitHub {
    owner = "EdouardBERGE";
    repo = "rasm";
    tag = "v${finalAttrs.version}";
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-4wxdusSPDGUvA9e7LDBy5WaR4+UqEOmwogcL4IXW/Ew=";
=======
<<<<<<< HEAD
    hash = "sha256-4wxdusSPDGUvA9e7LDBy5WaR4+UqEOmwogcL4IXW/Ew=";
=======
    hash = "sha256-vYbd9mzEeAr18nUc2GDfrq7VUJ1BRYZ/pcFQmBgYzmE=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-vYbd9mzEeAr18nUc2GDfrq7VUJ1BRYZ/pcFQmBgYzmE=";
=======
    hash = "sha256-4wxdusSPDGUvA9e7LDBy5WaR4+UqEOmwogcL4IXW/Ew=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  nativeBuildInputs = [ installShellFiles ];

  # by default the EXEC variable contains `rasm.exe`
  makeFlags = [ "EXEC=rasm" ];

  installPhase = ''
    runHook preInstall

    installBin rasm

    runHook postInstall
  '';

  meta = {
    homepage = "http://rasm.wikidot.com/english-index:home";
    changelog = "https://github.com/EdouardBERGE/rasm/releases/v${finalAttrs.version}";
    description = "Z80 assembler";
    mainProgram = "rasm";
    # use -n option to display all licenses
    license = lib.licenses.mit; # expat version
    maintainers = with lib.maintainers; [ sigmanificient ];
    platforms = lib.platforms.all;
  };
})
