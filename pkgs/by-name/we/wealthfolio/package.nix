{
  lib,
  stdenv,
  fetchFromGitHub,
  aws-lc,
  cargo-tauri,
  jq,
  libsoup_3,
  moreutils,
  nodejs,
  openssl,
  pkg-config,
  pnpm_10,
  fetchPnpmDeps,
  pnpmConfigHook,
  rustPlatform,
  sqlcipher,
  webkitgtk_4_1,
  wrapGAppsHook3,
  nix-update-script,
}:
stdenv.mkDerivation (finalAttrs: {
  pname = "wealthfolio";
  version = "3.14.0";

  src = fetchFromGitHub {
    owner = "wealthfolio";
    repo = "wealthfolio";
    rev = "v${finalAttrs.version}";
    hash = "sha256-NGOKpw11Ftf3l2otSn4by36ReNO/ljcWh6OzbllvfLU=";
  };

  pnpmDeps = fetchPnpmDeps {
    inherit (finalAttrs) src pname version;
    pnpm = pnpm_10;
    fetcherVersion = 4;
    hash = "sha256-a32GgywW9Krzo7AFkowg9kaO2M23utAC3y/cDsWSBP8=";
  };

  cargoRoot = ".";
  buildAndTestSubdir = finalAttrs.cargoRoot;

  cargoDeps = rustPlatform.fetchCargoVendor {
    inherit (finalAttrs)
      pname
      version
      src
      cargoRoot
      ;
    hash = "sha256-/WweNaFsALfd48qi4lHPAjjN1VN5pMgp8UYEjZKSXsA=";
  };

  nativeBuildInputs = [
    cargo-tauri.hook
    jq
    moreutils
    nodejs
    pkg-config
    pnpmConfigHook
    pnpm_10
    rustPlatform.cargoSetupHook
    wrapGAppsHook3
  ];

  buildInputs = [
    aws-lc
    libsoup_3
    openssl
    sqlcipher
    webkitgtk_4_1
  ];

  env.OPENSSL_NO_VENDOR = "1";

  postPatch = ''
    # Use the system CA certificates instead of the bundled Mozilla roots.
    substituteInPlace crates/http/src/lib.rs \
      --replace-fail \
        'reqwest::Client::builder().tls_certs_only(ROOTS.iter().cloned())' \
        'reqwest::Client::builder()'

    jq \
      '.plugins.updater.endpoints = [ ]
      | .bundle.createUpdaterArtifacts = false' \
      apps/tauri/tauri.conf.json \
      | sponge apps/tauri/tauri.conf.json
  '';

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Beautiful Private and Secure Desktop Investment Tracking Application";
    homepage = "https://wealthfolio.app/";
    license = lib.licenses.agpl3Only;
    mainProgram = "Wealthfolio";
    maintainers = with lib.maintainers; [
      kilianar
      luuumine
    ];
    platforms = lib.platforms.linux;
  };
})
