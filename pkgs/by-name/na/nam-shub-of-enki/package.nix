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
  version = "0-unstable-2026-12-14";

  strictDeps = true;
  __structuredAttrs = true;

  src = fetchFromForgejo {
    domain = "git.madhouse-project.org";
    owner = "iocaine";
    repo = "nam-shub-of-enki";
    rev = "c1c23d56319fb3bb9ef856a5e23c32f3100087a8";
    hash = "sha256-8k6LSGf5PryWvkVM0tFlH0P2ezZfx6axWyAI7J+7JxA=";
  };

  pgpgpg = rustPlatform.buildRustPackage {
    pname = "pgpgpg";
    version = "0-unstable-2026-12-10";

    __structuredAttrs = true;

    src = fetchFromForgejo {
      domain = "git.madhouse-project.org";
      owner = "algernon";
      repo = "pgpgpg";
      rev = "f3ab9185c29c2626a122a14ea788047925545769";
      hash = "sha256-xLnJJaoAAmPcaIsEMCp/RSQPmbeRGEsWU+4qIqoJ1Tg=";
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
