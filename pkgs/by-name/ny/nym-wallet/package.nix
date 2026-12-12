{
  lib,
  stdenv,
  rustPlatform,
  fetchFromGitHub,
  fetchPnpmDeps,
  pnpmConfigHook,
  pnpm_11,
  nodejs,
  cargo-tauri,
  jq,
  moreutils,
  pkg-config,
  wrapGAppsHook3,
  glib-networking,
  libsoup_3,
  openssl,
  webkitgtk_4_1,
  nix-update-script,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "nym-wallet";
  version = "1.2.24";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "nymtech";
    repo = "nym";
    tag = "nym-wallet-v${finalAttrs.version}";
    hash = "sha256-vGAGjODO5Srq+TCY0Z9l2XIVezcZ7MTi6ZYgY3SEWfw=";
  };

  pnpmWorkspaces = [ "@nymproject/nym-wallet-app..." ];

  pnpmDeps = fetchPnpmDeps {
    inherit (finalAttrs)
      pname
      version
      src
      pnpmWorkspaces
      ;
    pnpm = pnpm_11;
    fetcherVersion = 5;
    hash = "sha256-sCuU0ZZQp48MSgBf6pUpIEBtMjWIdGMB6Z91LGRRDOM=";
  };

  cargoRoot = "nym-wallet";
  buildAndTestSubdir = "nym-wallet/src-tauri";

  cargoHash = "sha256-FmZjiH/sXZprw4qMBjP9YblPIg4kLFck7AyWlfKQmSY=";

  patches = [
    ./disable-update-check.patch
  ];

  postPatch = ''
    substituteInPlace common/network-defaults/build.rs \
      --replace-fail '.exec()' '.no_deps().exec()'

    jq '.bundle.createUpdaterArtifacts = false' nym-wallet/src-tauri/tauri.conf.json \
      | sponge nym-wallet/src-tauri/tauri.conf.json
  '';

  nativeBuildInputs = [
    pnpmConfigHook
    pnpm_11
    nodejs
    cargo-tauri.hook
    jq
    moreutils
    pkg-config
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [
    wrapGAppsHook3
  ];

  buildInputs = [
    openssl
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [
    glib-networking
    libsoup_3
    webkitgtk_4_1
  ];

  env.OPENSSL_NO_VENDOR = true;

  preBuild = ''
    pnpm --filter '@nymproject/nym-wallet-app^...' run --if-present build
    pnpm --filter @nymproject/nym-wallet-app run webpack:prod
  '';

  passthru.updateScript = nix-update-script {
    extraArgs = [ "--version-regex=nym-wallet-v(.*)" ];
  };

  meta = {
    description = "Desktop wallet for NYM tokens";
    homepage = "https://nym.com/wallet";
    changelog = "https://github.com/nymtech/nym/blob/nym-wallet-v${finalAttrs.version}/nym-wallet/CHANGELOG.md";
    license = with lib.licenses; [
      mit
      asl20
    ];
    mainProgram = "NymWallet";
    maintainers = with lib.maintainers; [ kiara ];
    platforms = lib.platforms.linux ++ lib.platforms.darwin;
  };
})
