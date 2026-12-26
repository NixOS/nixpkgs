{
  lib,
  stdenv,
  rustPlatform,
  fetchFromGitHub,
  fetchPnpmDeps,
  pnpm_12,
  pnpmConfigHook,
  nodejs,
  pkg-config,
  postgresql,
  aws-lc,
  zstd,
  cacert,
  postgresqlTestHook,
  versionCheckHook,
  nix-update-script,
}:

let
  pnpm = pnpm_12;
in
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "wyrmrss";
  version = "0.43.1";

  src = fetchFromGitHub {
    owner = "wyrmrss";
    repo = "WyrmRSS";
    tag = "v${finalAttrs.version}";
    hash = "sha256-I9e4U1Qv8LYyX8TozLCisaBnef6OxHiESLE5c3dYTKQ=";
  };

  cargoHash = "sha256-OJYD302MPy/nEFzBTc8mrdJ0YmBoWJMI32kmKJLNYi4=";

  cargoBuildFlags = [
    "--package"
    "wyrm_server"
  ];

  pnpmRoot = "web";
  pnpmDeps = fetchPnpmDeps {
    inherit (finalAttrs) pname version src;
    sourceRoot = "${finalAttrs.src.name}/${finalAttrs.pnpmRoot}";
    inherit pnpm;
    fetcherVersion = 5;
    hash = "sha256-pd3fuSIqAKHlgMz/MYQQHPpkro83u98TjV+R0KCgJ/U=";
  };

  nativeBuildInputs = [
    pkg-config
    pnpmConfigHook
    pnpm
    nodejs
  ];

  buildInputs = [
    postgresql.lib
    aws-lc
    zstd
  ];

  preBuild = ''
    (cd "$pnpmRoot" && pnpm run build)
  '';

  # postgresqlTestHook is unsupported on Darwin
  doCheck = lib.meta.availableOn stdenv.buildPlatform postgresqlTestHook;

  nativeCheckInputs = [
    cacert
    postgresql
    postgresqlTestHook
  ];

  postgresqlTestSetupPost = ''
    export WYRM_DATABASE_CONNECTION="host=$PGHOST user=$PGUSER dbname=$PGDATABASE"
    export WYRM_PUBLIC_URL="http://localhost:3001"
  '';

  # Bundle the static web frontend for serving by a reverse proxy or NixOS module
  postInstall = ''
    mkdir -p "$out/share/wyrmrss"
    cp -r "$pnpmRoot/dist" "$out/share/wyrmrss/web"
  '';

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;

  passthru.updateScript = nix-update-script {
    extraArgs = [
      "--version-regex"
      "^v([0-9.]+)$"
    ];
  };

  __structuredAttrs = true;

  meta = {
    description = "Self-hosted RSS reader and aggregator";
    homepage = "https://wyrmrss.com/";
    changelog = "https://github.com/wyrmrss/WyrmRSS/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.agpl3Only;
    maintainers = with lib.maintainers; [
      tylerstyle
      kryoseu
    ];
    mainProgram = "wyrm-server";
  };
})
