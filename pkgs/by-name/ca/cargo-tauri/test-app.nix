{
  lib,
  stdenv,
  cargo-tauri,
  glib-networking,
  libayatana-appindicator,
  nodejs,
  openssl,
  pkg-config,
  pnpm_10,
  fetchPnpmDeps,
  pnpmConfigHook,
  rustPlatform,
  webkitgtk_4_1,
  wrapGAppsHook4,
}:
stdenv.mkDerivation (finalAttrs: {
  pname = "test-app";
  inherit (cargo-tauri) version src;

  postPatch = lib.optionalString stdenv.hostPlatform.isLinux ''
    substituteInPlace $cargoDepsCopy/*/libappindicator-sys-*/src/lib.rs \
      --replace "libayatana-appindicator3.so.1" "${libayatana-appindicator}/lib/libayatana-appindicator3.so.1"
  '';

  inherit (cargo-tauri) cargoDeps;

  pnpmDeps = fetchPnpmDeps {
    inherit (finalAttrs)
      pname
      version
      src
      ;
    pnpm = pnpm_10;

    fetcherVersion = 4;
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-m7haAF5ZIYG5NfsPwtzVF6Z83h/I4uT0YhNBk4ZXdpo=";
=======
<<<<<<< HEAD
    hash = "sha256-m7haAF5ZIYG5NfsPwtzVF6Z83h/I4uT0YhNBk4ZXdpo=";
=======
    hash = "sha256-5FqNTtf/i9dLeFyrOT9PJss3ON0cCC67Hnj9zHeDXeE=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-5FqNTtf/i9dLeFyrOT9PJss3ON0cCC67Hnj9zHeDXeE=";
=======
    hash = "sha256-m7haAF5ZIYG5NfsPwtzVF6Z83h/I4uT0YhNBk4ZXdpo=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  nativeBuildInputs = [
    cargo-tauri.hook

    nodejs
    pkg-config
    pnpmConfigHook
    pnpm_10
    rustPlatform.cargoCheckHook
    rustPlatform.cargoSetupHook
    wrapGAppsHook4
  ];

  buildInputs = [
    openssl
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [
    glib-networking
    libayatana-appindicator
    webkitgtk_4_1
  ];

  buildAndTestSubdir = "examples/api/src-tauri";

  # This example depends on the actual `api` package to be built in-tree
  preBuild = ''
    pnpm --filter '@tauri-apps/api' build
  '';
  postBuild = lib.optionalString stdenv.hostPlatform.isDarwin ''
    bundleDir="target/${stdenv.hostPlatform.rust.cargoShortTarget}/''${cargoBuildType:-release}/bundle/macos"
    touch "$bundleDir/.test-hidden-entry"
    touch "$bundleDir/test-visible-entry"
  '';

  # No one should be actually running this, so lets save some time
  buildType = "debug";
  doCheck = false;
  doInstallCheck = stdenv.hostPlatform.isDarwin;
  installCheckPhase = lib.optionalString stdenv.hostPlatform.isDarwin ''
    runHook preInstallCheck

    test -d "$out/Applications"

    shopt -s nullglob dotglob
    appBundles=("$out"/Applications/*.app)
    nonAppEntries=("$out"/Applications/*)
    shopt -u nullglob dotglob

    test "''${#appBundles[@]}" -gt 0

    for entry in "''${nonAppEntries[@]}"; do
      case "$entry" in
        *.app) ;;
        *)
          echo "unexpected non-.app entry in Applications: $entry" >&2
          exit 1
          ;;
      esac
    done

    runHook postInstallCheck
  '';

  meta = {
    inherit (cargo-tauri.hook.meta) platforms;
  };
})
