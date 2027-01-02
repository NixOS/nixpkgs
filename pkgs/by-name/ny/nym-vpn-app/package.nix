{
  lib,
  rustPlatform,
  fetchNpmDeps,
  nym-vpnd,
  aws-lc,
  cargo-tauri,
  glib-networking,
  libgit2,
  libayatana-appindicator,
  nodejs,
  npmHooks,
  openssl,
  pkg-config,
  protobuf,
  sqlite,
  webkitgtk_4_1,
  wrapGAppsHook4,
  zstd,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "nym-vpn-app";

  __structuredAttrs = true;

  # The app talks to the daemon over gRPC and must match its version. The
  # update script of nym-vpnd also updates the hashes of this package.
  inherit (nym-vpnd) version src;

  cargoRoot = "nym-vpn-app/src-tauri";
  buildAndTestSubdir = finalAttrs.cargoRoot;

  cargoHash = "sha256-ajJ5tgm/61TnjtaZcSpoX9xuRQtlImNrjRHs+9Uqq6c=";

  # This build script syncs a file of the nym workspace, which is not part of
  # the vendored crate.
  postPatch = ''
    echo 'fn main() {}' > "$cargoDepsCopy"/source-git-*/nym-network-defaults-*/build.rs

    # The tray icon library is loaded with dlopen.
    substituteInPlace "$cargoDepsCopy"/*/libappindicator-sys-*/src/lib.rs \
      --replace-fail "libayatana-appindicator3.so.1" \
        "${libayatana-appindicator}/lib/libayatana-appindicator3.so.1"
  '';

  npmRoot = "nym-vpn-app";
  npmDeps = fetchNpmDeps {
    name = "nym-vpn-app-${finalAttrs.version}-npm-deps";
    inherit (finalAttrs) src;
    sourceRoot = "${finalAttrs.src.name}/nym-vpn-app";
    hash = "sha256-yrbAzLKWuVlMEMcrjiZp0A+/oIMMml6T8riIsLqOS1U=";
  };

  # There is no git repository to read these from.
  env = {
    VERGEN_GIT_BRANCH = "HEAD";
    VERGEN_GIT_COMMIT_TIMESTAMP = "1970-01-01T00:00:00Z";
    VERGEN_GIT_SHA = finalAttrs.src.tag;
  };

  nativeBuildInputs = [
    cargo-tauri.hook
    nodejs
    npmHooks.npmConfigHook
    pkg-config
    protobuf
    wrapGAppsHook4
  ];

  buildInputs = [
    aws-lc
    glib-networking
    libayatana-appindicator
    libgit2
    openssl
    sqlite
    webkitgtk_4_1
    zstd
  ];

  # The test suite regenerates TypeScript bindings in the source tree.
  doCheck = false;

  meta = {
    description = "Desktop client for NymVPN, a VPN client for the Nym mixnet";
    homepage = "https://nymvpn.com";
    changelog = "https://github.com/nymtech/nym-vpn-client/releases/tag/nym-vpn-v${finalAttrs.version}";
    license = lib.licenses.gpl3Only;
    maintainers = with lib.maintainers; [ rachyandco ];
    mainProgram = "nym-vpn-app";
    platforms = lib.platforms.linux;
  };
})
