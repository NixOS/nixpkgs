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
  version = "1.0.2";
  src = fetchFromGitHub {
    owner = "BenTheCyberOne";
    repo = "Copperhound";
    tag = "v${version}";
    hash = "sha256-tzEvmwG/lboKK79x64yY6HUHfmCEEFzqQvmB4FuI/7Y=";
  };

  web = buildNpmPackage {
    pname = "copperhound-web";
    inherit version src;

    sourceRoot = "${src.name}/web";

    npmDepsHash = "sha256-wNVW1I8nG3rJuHaWHTRVhxrhEW/wy7Vh6tOHEPSAqHY=";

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

  cargoHash = "sha256-LBjLlfpShiDeWljaTn1m7be6yRTaCafC/u6+Z477Y6w=";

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
