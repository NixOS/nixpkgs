{
  lib,
  rustPlatform,
  fetchFromGitHub,
  fetchPnpmDeps,
  pnpm_11_latest,
  pnpmConfigHook,
  nodejs,
  python3,
  pkg-config,
  sqlite,
  zstd,
  aws-lc,
  stdenv,
  open-policy-agent,
  cctools,
  nix-update-script,
  versionCheckHook,
  buildPackages,
  nixosTests,
}:
let
  pnpm = pnpm_11_latest;
in
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "matrix-authentication-service";
  version = "1.31.1";

  src = fetchFromGitHub {
    owner = "element-hq";
    repo = "matrix-authentication-service";
    tag = "v${finalAttrs.version}";
    hash = "sha256-wrPw9iSZ7/NwQ+krvL8vNwKs5OrkTyY6WubRgUHDs8g=";
  };

  patches = [ ./remove-runtime.patch ];

  cargoHash = "sha256-M0idfjG1QSUmYFJfEVDjVQqlMiITkd9JFKosRWeE2Vg=";

  pnpmDeps = fetchPnpmDeps {
    inherit (finalAttrs)
      pname
      version
      src
      patches
      ;
    inherit pnpm;
    fetcherVersion = 4;
    hash = "sha256-iEg+1c6/nGZZyBRBsKJMoKp9DoHMhSu6PlPJ9fdS5Jk=";
  };

  pnpmRoot = "frontend";

  nativeBuildInputs = [
    pkg-config
    open-policy-agent
    pnpmConfigHook
    pnpm
    nodejs
    (python3.withPackages (ps: [ ps.setuptools ])) # Used by gyp
  ]
  ++ lib.optional stdenv.hostPlatform.isDarwin cctools; # libtool used by gyp;

  buildInputs = [
    sqlite
    zstd
    aws-lc
  ];

  depsBuildBuild = [ buildPackages.stdenv.cc ];

  env = {
    ZSTD_SYS_USE_PKG_CONFIG = true;
    VERGEN_GIT_DESCRIBE = finalAttrs.version;
  };

  buildNoDefaultFeatures = true;

  buildFeatures = [ "dist" ];

  postPatch = ''
    substituteInPlace crates/config/src/sections/http.rs \
      --replace-fail ./share/assets/    "$out/share/$pname/assets/"
    substituteInPlace crates/config/src/sections/templates.rs \
      --replace-fail ./share/templates/    "$out/share/$pname/templates/" \
      --replace-fail ./share/translations/    "$out/share/$pname/translations/" \
      --replace-fail ./share/manifest.json "$out/share/$pname/assets/manifest.json"
    substituteInPlace crates/config/src/sections/policy.rs \
      --replace-fail ./share/policy.wasm "$out/share/$pname/policy.wasm"
  '';

  preBuild = ''
    make -C policies
    (cd "$pnpmRoot" && npm run build)
  '';

  # Adapted from https://github.com/element-hq/matrix-authentication-service/blob/v0.20.0/.github/workflows/build.yaml#L75-L84
  postInstall = ''
    install -Dm444 -t "$out/share/$pname"        "policies/policy.wasm"
    install -Dm444 -t "$out/share/$pname"        "$pnpmRoot/dist/manifest.json"
    install -Dm444 -t "$out/share/$pname/assets" "$pnpmRoot/dist/"*
    cp -r templates   "$out/share/$pname/templates"
    cp -r translations   "$out/share/$pname/translations"
  '';

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;
  passthru = {
    tests = { inherit (nixosTests) matrix-authentication-service; };
    updateScript = nix-update-script {
      extraArgs = [
        # avoid unstable pre‐releases
        "--version-regex"
        "^v([0-9.]+)$"
      ];
    };
  };

  meta = {
    description = "OAuth2.0 + OpenID Provider for Matrix Homeservers";
    homepage = "https://github.com/element-hq/matrix-authentication-service";
    changelog = "https://github.com/element-hq/matrix-authentication-service/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.agpl3Only;
    teams = [ lib.teams.matrix ];
    mainProgram = "mas-cli";
  };
})
