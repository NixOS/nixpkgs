{
  lib,
  fetchFromGitHub,
  stdenvNoCC,
  yarn,
  yarnConfigHook,
  yarnBuildHook,
  nodejs_24,
  fetchYarnDeps,
  buildGoModule,
  go-bindata,
  versionCheckHook,
  nix-update-script,
}:
let
  pname = "fleet";
  version = "5.0.1";
  src = fetchFromGitHub {
    owner = "fleetdm";
    repo = "fleet";
    tag = "fleet-v${version}";
    hash = "sha256-E9QABFRVEjMME14ih7Hr4eBNL4rvsZulfe3aROnTYzc=";
  };

  frontend = stdenvNoCC.mkDerivation {
    pname = "${pname}-frontend";
    inherit version src;

    __structuredAttrs = true;
    strictDeps = true;

    nativeBuildInputs = [
      (yarnConfigHook.override {
        yarn = yarn.override {
          nodejs = nodejs_24;
        };
      })
      yarnBuildHook
      nodejs_24
    ];

    yarnOfflineCache = fetchYarnDeps {
      yarnLock = src + "/yarn.lock";
      hash = "sha256-/lxXrSURua5+5Eb9QbDwG3B1DxNhxnaiXCoc1yVwzIU=";
    };

    NODE_ENV = "production";
    yarnBuildScript = "webpack";

    preBuild = ''
      yarn --offline generate:osquery-sql-parser
    '';

    installPhase = ''
      runHook preInstall

      mkdir -p $out/assets
      cp -r assets/* $out/assets/

      mkdir -p $out/frontend/templates
      cp frontend/templates/react.tmpl $out/frontend/templates/react.tmpl

      runHook postInstall
    '';
  };
in
buildGoModule (finalAttrs: {
  inherit pname version src;

  __structuredAttrs = true;

  vendorHash = "sha256-0/KCVxlG/tc1JtJWhzxIdj0WgE5GdX5QKR4POCk+WgM=";

  subPackages = [
    "cmd/fleet"
  ];

  ldflags = [
    "-X github.com/fleetdm/fleet/v4/server/version.appName=fleet"
    "-X github.com/fleetdm/fleet/v4/server/version.version=${finalAttrs.version}"
  ];

  nativeBuildInputs = [ go-bindata ];

  preBuild = ''
    cp -r ${frontend}/assets/* assets
    cp -r ${frontend}/frontend/templates/react.tmpl frontend/templates/react.tmpl

    go-bindata -pkg=bindata -tags full \
      -o=server/bindata/generated.go \
      frontend/templates/ assets/... server/mail/templates
  '';

  tags = [ "full" ];

  checkFlags = [
    # Hardcoded dev license JWT in cmd/fleet/serve.go expires periodically
    "-skip=^TestInitLicense/dev_license$"
  ];

  doInstallCheck = true;
  versionCheckProgramArg = "version";
  nativeInstallCheckInputs = [
    versionCheckHook
  ];

  __darwinAllowLocalNetworking = true;

  passthru = {
    inherit frontend;
    updateScript = nix-update-script {
      extraArgs = [
        "--version-regex"
        "^fleet-v(\\d+\\.\\d+\\.\\d+)$"
        "--subpackage"
        "frontend"
      ];
    };
  };

  meta = {
    homepage = "https://github.com/fleetdm/fleet";
    changelog = "https://github.com/fleetdm/fleet/releases/tag/fleet-v${finalAttrs.version}";
    description = "CLI tool to launch Fleet server";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [
      asauzeau
      lesuisse
      bddvlpr
      mfairley
    ];
    mainProgram = "fleet";
  };
})
