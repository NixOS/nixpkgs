{
  lib,
  rustPlatform,
  fetchFromGitHub,
  fetchPnpmDeps,
  pnpm_11,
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
  pnpm = pnpm_11;
in
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "matrix-authentication-service";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "1.30.0";
=======
<<<<<<< HEAD
  version = "1.30.0";
=======
  version = "1.31.0";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "1.31.0";
=======
  version = "1.30.0";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  src = fetchFromGitHub {
    owner = "element-hq";
    repo = "matrix-authentication-service";
    tag = "v${finalAttrs.version}";
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-ArdXvBK9E1FEbnY/5p/P5F270hll9frk70QInGWEYmM=";
=======
<<<<<<< HEAD
    hash = "sha256-ArdXvBK9E1FEbnY/5p/P5F270hll9frk70QInGWEYmM=";
=======
    hash = "sha256-GVM50gLyyj9izDaWiS7erxg6O2sv/Qoi8cmInO6Zn0k=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-GVM50gLyyj9izDaWiS7erxg6O2sv/Qoi8cmInO6Zn0k=";
=======
    hash = "sha256-ArdXvBK9E1FEbnY/5p/P5F270hll9frk70QInGWEYmM=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  patches = [ ./remove-runtime.patch ];

<<<<<<< HEAD
<<<<<<< HEAD
  cargoHash = "sha256-D6ZcgD6aq00kwcC2OPV2Axwion2366Tnpc40R45WN68=";
=======
<<<<<<< HEAD
  cargoHash = "sha256-D6ZcgD6aq00kwcC2OPV2Axwion2366Tnpc40R45WN68=";
=======
  cargoHash = "sha256-KRzsor4o6Zt7tdvRU9uT4X5+8Ijy+PSdURh2mENE628=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  cargoHash = "sha256-KRzsor4o6Zt7tdvRU9uT4X5+8Ijy+PSdURh2mENE628=";
=======
  cargoHash = "sha256-D6ZcgD6aq00kwcC2OPV2Axwion2366Tnpc40R45WN68=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  pnpmDeps = fetchPnpmDeps {
    inherit (finalAttrs)
      pname
      version
      src
      patches
      ;
    inherit pnpm;
    fetcherVersion = 4;
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-3p9VzPWxU/Hqw+OeIfehuzhOJ6TZfO9wSMfAjttPxGQ=";
=======
<<<<<<< HEAD
    hash = "sha256-3p9VzPWxU/Hqw+OeIfehuzhOJ6TZfO9wSMfAjttPxGQ=";
=======
    hash = "sha256-iEg+1c6/nGZZyBRBsKJMoKp9DoHMhSu6PlPJ9fdS5Jk=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-iEg+1c6/nGZZyBRBsKJMoKp9DoHMhSu6PlPJ9fdS5Jk=";
=======
    hash = "sha256-3p9VzPWxU/Hqw+OeIfehuzhOJ6TZfO9wSMfAjttPxGQ=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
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
