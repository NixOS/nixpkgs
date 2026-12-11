{
  lib,
  fetchFromGitHub,
  stdenvNoCC,
  nix-update-script,
}:

stdenvNoCC.mkDerivation {
  pname = "mozcdic-ut-jawiki";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "0-unstable-2026-11-03";
=======
<<<<<<< HEAD
  version = "0-unstable-2026-11-03";
=======
  version = "0-unstable-2026-12-10";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "0-unstable-2026-12-10";
=======
  version = "0-unstable-2026-11-03";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  src = fetchFromGitHub {
    owner = "utuhiro78";
    repo = "mozcdic-ut-jawiki";
<<<<<<< HEAD
<<<<<<< HEAD
    rev = "cd3c637e2e41042da3d66e6268891d619eb8951f";
    hash = "sha256-q9S7K1rcy1qvJ3VRLt7To79eb/xzbUjNrbpbnBmTMmc=";
=======
<<<<<<< HEAD
    rev = "cd3c637e2e41042da3d66e6268891d619eb8951f";
    hash = "sha256-q9S7K1rcy1qvJ3VRLt7To79eb/xzbUjNrbpbnBmTMmc=";
=======
    rev = "365cfde5ccc60a9fd980a15d83d30572f4839e4b";
    hash = "sha256-b1p96dcORM7h1bKa0T+G8eTturVtkbny+8wf+3FmVp4=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    rev = "365cfde5ccc60a9fd980a15d83d30572f4839e4b";
    hash = "sha256-b1p96dcORM7h1bKa0T+G8eTturVtkbny+8wf+3FmVp4=";
=======
    rev = "cd3c637e2e41042da3d66e6268891d619eb8951f";
    hash = "sha256-q9S7K1rcy1qvJ3VRLt7To79eb/xzbUjNrbpbnBmTMmc=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  installPhase = ''
    runHook preInstall

    install -Dt $out mozcdic-ut-jawiki.txt.bz2

    runHook postInstall
  '';

  passthru.updateScript = nix-update-script {
    extraArgs = [
      "--version"
      "branch"
    ];
  };

  meta = {
    description = "Dictionary generated from the Japanese Wikipedia for Mozc";
    homepage = "https://github.com/utuhiro78/mozcdic-ut-jawiki";
    license = with lib.licenses; [
      asl20
      cc-by-sa-40
    ];
    maintainers = with lib.maintainers; [ pineapplehunter ];
    platforms = lib.platforms.all;
  };
}
