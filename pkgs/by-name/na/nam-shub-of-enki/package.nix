{
  lib,
  stdenvNoCC,
  fetchFromForgejo,
  rustPlatform,
  emacs,
  emacsPackagesFor,
  iocaine,
  just,
  _experimental-update-script-combinators,
  unstableGitUpdater,
  nix-update-script,
}:

stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "nam-shub-of-enki";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "0-unstable-2026-11-13";
=======
<<<<<<< HEAD
  version = "0-unstable-2026-11-13";
=======
  version = "0-unstable-2026-12-14";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "0-unstable-2026-12-14";
=======
  version = "0-unstable-2026-11-13";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  strictDeps = true;
  __structuredAttrs = true;

  src = fetchFromForgejo {
    domain = "git.madhouse-project.org";
    owner = "iocaine";
    repo = "nam-shub-of-enki";
<<<<<<< HEAD
<<<<<<< HEAD
    rev = "e520001663ac99fc7ec2d37c7da9193d95e5c3f4";
    hash = "sha256-BPBE1FukoVNE5fCvYS54qMSBvtRvpt3Kuq2L+yOiJPs=";
=======
<<<<<<< HEAD
    rev = "e520001663ac99fc7ec2d37c7da9193d95e5c3f4";
    hash = "sha256-BPBE1FukoVNE5fCvYS54qMSBvtRvpt3Kuq2L+yOiJPs=";
=======
    rev = "c1c23d56319fb3bb9ef856a5e23c32f3100087a8";
    hash = "sha256-8k6LSGf5PryWvkVM0tFlH0P2ezZfx6axWyAI7J+7JxA=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    rev = "c1c23d56319fb3bb9ef856a5e23c32f3100087a8";
    hash = "sha256-8k6LSGf5PryWvkVM0tFlH0P2ezZfx6axWyAI7J+7JxA=";
=======
    rev = "e520001663ac99fc7ec2d37c7da9193d95e5c3f4";
    hash = "sha256-BPBE1FukoVNE5fCvYS54qMSBvtRvpt3Kuq2L+yOiJPs=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  pgpgpg = rustPlatform.buildRustPackage {
    pname = "pgpgpg";
<<<<<<< HEAD
<<<<<<< HEAD
    version = "0-unstable-2026-05-27";
=======
<<<<<<< HEAD
    version = "0-unstable-2026-05-27";
=======
    version = "0-unstable-2026-12-10";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    version = "0-unstable-2026-12-10";
=======
    version = "0-unstable-2026-05-27";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

    __structuredAttrs = true;

    src = fetchFromForgejo {
      domain = "git.madhouse-project.org";
      owner = "algernon";
      repo = "pgpgpg";
<<<<<<< HEAD
<<<<<<< HEAD
      rev = "84da504e55c4860a7d72b2c121b7a0ecc5b118ca";
      hash = "sha256-FSbxmuFerb6hs24Ety1/YCQd876oDe4wo3Fbjh3Mcoo=";
=======
<<<<<<< HEAD
      rev = "84da504e55c4860a7d72b2c121b7a0ecc5b118ca";
      hash = "sha256-FSbxmuFerb6hs24Ety1/YCQd876oDe4wo3Fbjh3Mcoo=";
=======
      rev = "f3ab9185c29c2626a122a14ea788047925545769";
      hash = "sha256-xLnJJaoAAmPcaIsEMCp/RSQPmbeRGEsWU+4qIqoJ1Tg=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
      rev = "f3ab9185c29c2626a122a14ea788047925545769";
      hash = "sha256-xLnJJaoAAmPcaIsEMCp/RSQPmbeRGEsWU+4qIqoJ1Tg=";
=======
      rev = "84da504e55c4860a7d72b2c121b7a0ecc5b118ca";
      hash = "sha256-FSbxmuFerb6hs24Ety1/YCQd876oDe4wo3Fbjh3Mcoo=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    };

    cargoHash = "sha256-Askh1l/tt32JoWuwjE3vKy1/5q20v/5B/PlPQTTX2pA=";
  };

  emacs = (emacsPackagesFor emacs).emacsWithPackages (
    epkgs:
    (with epkgs; [
      org-roam
      ox-hugo
      projectile
    ])
  );

  nativeBuildInputs = [
    just
    finalAttrs.emacs
    finalAttrs.pgpgpg
  ];

  nativeCheckInputs = [ iocaine ];

  doCheck = true;

  buildPhase = ''
    runHook preBuild

    just build code

    runHook postBuild
  '';

  checkPhase = ''
    runHook preCheck

    just build tests

    runHook postCheck
  '';

  installPhase = ''
    runHook preInstall

    mkdir -p $out
    cp -prd out/* $out/

    runHook postInstall
  '';

  passthru.updateScript = _experimental-update-script-combinators.sequence [
    (unstableGitUpdater { hardcodeZeroVersion = true; })
    (nix-update-script {
      attrPath = "nam-shub-of-enki.pgpgpg";
      extraArgs = [ "--version=branch" ];
    })
  ];

  meta = {
    description = "Bot detection and classification module for Iocaine";
    longDescription = ''
      This package provides a `nam-shub-of-enki` request handler for use with `pkgs.iocaine`.

      On NixOS, this module be used with the following configuration:
      ```nix
      {
        services.iocaine.settings.handler.nam-shub-of-enki = {
          path = pkgs.nam-shub-of-enki;
          language = "roto";
        };
      }
      ```

      Additional configuration is needed for a working module. See the [upstream documentation](https://3.nam-shub-of-enki.iocaine.madhouse-project.org).
    '';
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [
      defelo
      sigmasquadron
    ];
    inherit (iocaine.meta) platforms;
    homepage = "https://git.madhouse-project.org/iocaine/nam-shub-of-enki";
  };
})
