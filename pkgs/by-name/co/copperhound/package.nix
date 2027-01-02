{
  lib,
  aws-lc,
  buildNpmPackage,
  fetchFromGitHub,
  makeWrapper,
  nix-update-script,
  pkg-config,
  rustPlatform,
  versionCheckHook,
}:

let
  version = "1.0.3";
  src = fetchFromGitHub {
    owner = "BenTheCyberOne";
    repo = "Copperhound";
    tag = "v${version}";
    hash = "sha256-lc6Oh8T4eCnOmbsDorWJevhyxp8VrSJ0JL//nI012hE=";
  };

  web = buildNpmPackage {
    pname = "copperhound-web";
    inherit version src;

    sourceRoot = "${src.name}/web";

    npmDepsHash = "sha256-6wjWNkfQyztZZ2Qh6dM4eAi1AZQbAwttRPZhglCl0mw=";

    installPhase = ''
      runHook preInstall
      cp -r dist $out
      runHook postInstall
    '';
  };
in

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "copperhound";
  inherit version src;

  __structuredAttrs = true;

  cargoHash = "sha256-BAPE1LGGuVwy7TOnvS7wwX+yVh/5UTdajeT91OdLmp8=";

  nativeBuildInputs = [
    makeWrapper
    pkg-config
  ];

  buildInputs = [ aws-lc ];

  nativeInstallCheckInputs = [ versionCheckHook ];

  doInstallCheck = true;

  postInstall = ''
    wrapProgram $out/bin/copperhound \
      --set COPPERHOUND_WEB_DIR ${web}
  '';

  passthru = {
    inherit web;
    updateScript = nix-update-script { };
  };

  meta = {
    description = "Attack-path analysis for AD, ADCS and Entra ID";
    homepage = "https://github.com/BenTheCyberOne/Copperhound";
    changelog = "https://github.com/BenTheCyberOne/Copperhound/blob/${src.rev}/CHANGELOG.md";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ fab ];
    mainProgram = "copperhound";
  };
})
