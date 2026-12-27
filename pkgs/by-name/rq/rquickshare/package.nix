{
  lib,
  cargo-tauri,
  fetchFromGitHub,
  glib-networking,
  libayatana-appindicator,
  libsoup_3,
  nix-update-script,
  nodejs,
  openssl,
  pkg-config,
  pnpm_10,
  fetchPnpmDeps,
  pnpmConfigHook,
  protobuf,
  rustPlatform,
  stdenv,
  webkitgtk_4_1,
  wrapGAppsHook4,
}:
let
  # upstream still uses pnpm 8 though
  pnpm = pnpm_10;
in
rustPlatform.buildRustPackage rec {
  pname = "rquickshare";
  version = "0.11.5";

  src = fetchFromGitHub {
    owner = "Martichou";
    repo = "rquickshare";
    tag = "v${version}";
    hash = "sha256-DZdzk0wqKhVa51PgQf8UsAY6EbGKvRIGru71Z8rvrwA=";
  };

  patches = [
    ./fix-pnpm-outdated-lockfile.patch
    ./fix-pnpm-lock-file-tauri-minor-version-mismatch.patch
  ];

  # from https://github.com/NixOS/nixpkgs/blob/04e40bca2a68d7ca85f1c47f00598abb062a8b12/pkgs/by-name/ca/cargo-tauri/test-app.nix#L23-L26
  postPatch = lib.optionalString stdenv.hostPlatform.isLinux ''
    substituteInPlace $cargoDepsCopy/*/libappindicator-sys-*/src/lib.rs \
      --replace-fail "libayatana-appindicator3.so.1" "${libayatana-appindicator}/lib/libayatana-appindicator3.so.1"

    # Workaround for rust-lang/rust#148922 (never-type fallback in bluer 0.17.3)
    # Remove once upstream updates bluer: https://github.com/Martichou/rquickshare/issues/459
    substituteInPlace $cargoDepsCopy/*/bluer-0.17.3/src/adapter.rs \
      --replace-fail 'self.call_method("SetDiscoveryFilter"' 'self.call_method::<_, ()>("SetDiscoveryFilter"' \
      --replace-fail 'self.call_method("StartDiscovery"' 'self.call_method::<_, ()>("StartDiscovery"' \
      --replace-fail 'self.call_method("RemoveDevice"' 'self.call_method::<_, ()>("RemoveDevice"'
    substituteInPlace $cargoDepsCopy/*/bluer-0.17.3/src/adv.rs \
      --replace-fail 'proxy.method_call(MANAGER_INTERFACE, "RegisterAdvertisement"' 'proxy.method_call::<(), _, _, _>(MANAGER_INTERFACE, "RegisterAdvertisement"'
    substituteInPlace $cargoDepsCopy/*/bluer-0.17.3/src/agent.rs \
      --replace-fail 'proxy.method_call(MANAGER_INTERFACE, "RegisterAgent"' 'proxy.method_call::<(), _, _, _>(MANAGER_INTERFACE, "RegisterAgent"' \
      --replace-fail 'proxy.method_call(MANAGER_INTERFACE, "RequestDefaultAgent"' 'proxy.method_call::<(), _, _, _>(MANAGER_INTERFACE, "RequestDefaultAgent"'
    substituteInPlace $cargoDepsCopy/*/bluer-0.17.3/src/gatt/local.rs \
      --replace-fail 'proxy.method_call(MANAGER_INTERFACE, "RegisterApplication"' 'proxy.method_call::<(), _, _, _>(MANAGER_INTERFACE, "RegisterApplication"' \
      --replace-fail '.method_call(MANAGER_INTERFACE, "RegisterApplication"' '.method_call::<(), _, _, _>(MANAGER_INTERFACE, "RegisterApplication"'
    substituteInPlace $cargoDepsCopy/*/bluer-0.17.3/src/gatt/remote.rs \
      --replace-fail 'self.call_method("WriteValue"' 'self.call_method::<_, ()>("WriteValue"' \
      --replace-fail 'self.call_method("StartNotify"' 'self.call_method::<_, ()>("StartNotify"'
    substituteInPlace $cargoDepsCopy/*/bluer-0.17.3/src/mesh/management.rs \
      --replace-fail 'self.call_method("AddNode"' 'self.call_method::<_, ()>("AddNode"'
    substituteInPlace $cargoDepsCopy/*/bluer-0.17.3/src/mesh/network.rs \
      --replace-fail 'self.call_method("Join"' 'self.call_method::<_, ()>("Join"'
    substituteInPlace $cargoDepsCopy/*/bluer-0.17.3/src/mesh/node.rs \
      --replace-fail 'self.call_method("Publish"' 'self.call_method::<_, ()>("Publish"' \
      --replace-fail 'self.call_method("Send"' 'self.call_method::<_, ()>("Send"' \
      --replace-fail 'self.call_method("DevKeySend"' 'self.call_method::<_, ()>("DevKeySend"' \
      --replace-fail 'self.call_method("AddAppKey"' 'self.call_method::<_, ()>("AddAppKey"'
    substituteInPlace $cargoDepsCopy/*/bluer-0.17.3/src/monitor.rs \
      --replace-fail 'proxy.method_call(MANAGER_INTERFACE, "RegisterMonitor"' 'proxy.method_call::<(), _, _, _>(MANAGER_INTERFACE, "RegisterMonitor"'
    substituteInPlace $cargoDepsCopy/*/bluer-0.17.3/src/rfcomm/profile.rs \
      --replace-fail '.method_call(' '.method_call::<(), _, _, _>('
  '';

  pnpmRoot = "app/main";
  pnpmDeps = fetchPnpmDeps {
    inherit
      pname
      version
      src
      patches
      pnpm
      ;
    postPatch = "cd ${pnpmRoot}";
    fetcherVersion = 4;
    hash = "sha256-uugI9ztwHPYn7WdXfo3XlBxjhVczGnpWvTb3IEMJUqg=";
  };

  cargoRoot = "app/main/src-tauri";
  buildAndTestSubdir = cargoRoot;
  cargoPatches = [
    ./remove-code-signing-darwin.patch
  ];
  cargoHash = "sha256-9LFMWr/TQZ0nolQykrsGR2aqrSWIXoPZRLYO4mjTmpg=";

  nativeBuildInputs = [
    cargo-tauri.hook

    # Setup pnpm
    nodejs
    pnpmConfigHook
    pnpm

    protobuf
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [
    pkg-config
    wrapGAppsHook4
  ];

  buildInputs = lib.optionals stdenv.hostPlatform.isLinux [
    glib-networking
    libayatana-appindicator
    libsoup_3
    openssl
    webkitgtk_4_1
  ];

  env.OPENSSL_NO_VENDOR = 1;

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Rust implementation of NearbyShare/QuickShare from Android for Linux and macOS";
    homepage = "https://github.com/Martichou/rquickshare";
    changelog = "https://github.com/Martichou/rquickshare/blob/v${version}/CHANGELOG.md";
    license = lib.licenses.gpl3Plus;
    mainProgram = "rquickshare";
    maintainers = with lib.maintainers; [
      PerchunPak
      luftmensch-luftmensch
      sarunint
    ];
  };
}
