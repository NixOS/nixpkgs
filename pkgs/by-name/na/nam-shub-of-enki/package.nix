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
  version = "0-unstable-2026-11-13";

  strictDeps = true;
  __structuredAttrs = true;

  src = fetchFromForgejo {
    domain = "git.madhouse-project.org";
    owner = "iocaine";
    repo = "nam-shub-of-enki";
    rev = "e520001663ac99fc7ec2d37c7da9193d95e5c3f4";
    hash = "sha256-BPBE1FukoVNE5fCvYS54qMSBvtRvpt3Kuq2L+yOiJPs=";
  };

  pgpgpg = rustPlatform.buildRustPackage {
    pname = "pgpgpg";
    version = "0-unstable-2026-05-27";

    __structuredAttrs = true;

    src = fetchFromForgejo {
      domain = "git.madhouse-project.org";
      owner = "algernon";
      repo = "pgpgpg";
      rev = "84da504e55c4860a7d72b2c121b7a0ecc5b118ca";
      hash = "sha256-FSbxmuFerb6hs24Ety1/YCQd876oDe4wo3Fbjh3Mcoo=";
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
