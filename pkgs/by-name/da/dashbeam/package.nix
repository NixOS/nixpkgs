{
  lib,
  fetchFromGitHub,
  rustPlatform,
  cargo-tauri,
  pkg-config,
  wrapGAppsHook3,
  nodejs_22,
  pnpm_10,
  fetchPnpmDeps,
  pnpmConfigHook,
  jq,
  gtk3,
  webkitgtk_4_1,
  libsoup_3,
  glib-networking,
  openssl,
  aws-lc,
  libayatana-appindicator,
  librsvg,
  dbus,
  gdk-pixbuf,
  at-spi2-atk,
  nix-update-script,
}:

let
  version = "0.7.4";

  src = fetchFromGitHub {
    owner = "tonyantony300";
    repo = "dashbeam";
    rev = "v0.7.4";
    hash = "sha256-Mpui0swLZvEuGxRfluDdEJ4dqxOZNd2YfJWNcJMq1Zo=";
  };

  commonMeta = {
    description = "P2P file transfer with NAT hole punching, built on iroh";
    longDescription = ''
      P2P file transfer with NAT hole punching, built on iroh. Nearby device
      discovery uses mDNS on UDP port 5353. On NixOS, allow it with
      `networking.firewall.allowedUDPPorts = [ 5353 ];` if nearby devices cannot
      see each other. Manual tickets, paired devices and relay connections do not
      depend on mDNS.
    '';
    homepage = "https://github.com/tonyantony300/dashbeam";
    license = lib.licenses.agpl3Only;
    maintainers = with lib.maintainers; [ myul ];
    platforms = lib.platforms.linux;
    sourceProvenance = with lib.sourceTypes; [ fromSource ];
  };

  dashbeam-cli = rustPlatform.buildRustPackage {
    pname = "dashbeam-cli";
    inherit version src;

    __structuredAttrs = true;

    cargoRoot = "engine";
    buildAndTestSubdir = "engine";
    cargoBuildFlags = [
      "--package"
      "dashbeam-cli"
    ];
    cargoHash = "sha256-Xs2BJM9iPBRXDlFIlG6L+THtyetPrRDxCaxV9H4sZ4k=";

    doCheck = false;

    meta = commonMeta // {
      description = "P2P file transfer CLI and MCP server";
      mainProgram = "dashbeam";
    };
  };

in
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "dashbeam";
  inherit version src;

  __structuredAttrs = true;

  # The Cargo workspace lives in src-tauri/; engine/ is a path dependency of it.
  # cargo-tauri.hook only points CARGO_TARGET_DIR at ./target when this is set,
  # and its install step reads $targetDir/bundle/deb/*/data/usr -- without it the
  # artifacts land in src-tauri/target and that glob matches nothing.
  cargoRoot = "src-tauri";
  buildAndTestSubdir = finalAttrs.cargoRoot;
  cargoHash = "sha256-5xSconr5TISsldfKXHXALBNpxce8Zdym+80Q21S4Hd8=";

  pnpmDeps = fetchPnpmDeps {
    inherit (finalAttrs) pname version src;
    pnpm = pnpm_10;
    fetcherVersion = 4;
    hash = "sha256-aZm/RYtr38pA/O50wF8+W0wQoxTkix7r/dK4Y3zQ4gU=";
  };

  nativeBuildInputs = [
    cargo-tauri.hook
    pkg-config
    wrapGAppsHook3
    nodejs_22
    pnpm_10
    pnpmConfigHook
    jq
  ];

  buildInputs = [
    gtk3
    webkitgtk_4_1
    libsoup_3
    glib-networking # TLS inside the webview
    # rustPlatform.cargoSetupHook forces aws-lc-sys onto the system AWS-LC;
    # without this the build script probes OpenSSL first and gives up.
    aws-lc
    openssl # reqwest, via default-tls
    libayatana-appindicator # tray-icon feature
    librsvg
    dbus # tray and notifications
    gdk-pixbuf
    at-spi2-atk
  ];

  postPatch = ''
    # Upstream's beforeBuildCommand also runs `pnpm run build:wasm`, which compiles
    # the wasm-bridge crate for wasm32 and requires wasm-bindgen. That bridge only
    # serves the browser build: vite.config.ts aliases `wasm-bridge-engine` to
    # frontend/src/wasm/wasm-bridge-stub.ts unless the mode is `web`. Skip it.
    #
    # The updater must not reach upstream. Emptying the endpoint list keeps the
    # plugin's config deserialisable (removing the key entirely makes the plugin
    # panic at startup) while leaving it with nowhere to download from — its
    # self-update would write into the store, which cannot work.
    jq '
      .build.beforeBuildCommand = "pnpm run build"
      | .plugins.updater.endpoints = []
      | .bundle.createUpdaterArtifacts = false
    ' src-tauri/tauri.conf.json > tauri.conf.json.tmp
    mv tauri.conf.json.tmp src-tauri/tauri.conf.json
  '';

  # libappindicator-sys dlopen()s libayatana-appindicator3.so.1 when the tray is
  # set up, so the library never shows up in DT_NEEDED and no RPATH is generated
  # for it. Without it the binary panics right after the window is created; the
  # wrapper puts the directory on LD_LIBRARY_PATH, which dlopen() always honours.
  preFixup = ''
    gappsWrapperArgs+=(--suffix LD_LIBRARY_PATH : "${lib.makeLibraryPath [ libayatana-appindicator ]}")
  '';

  # cargo-tauri.hook installs $targetDir/bundle/deb/*/data/usr into $out itself.
  # The desktop app must not take the standard command from the CLI.
  postInstall = ''
    if [ -e $out/bin/DashBeam ]; then
      mv $out/bin/DashBeam $out/bin/dashbeam-gui
    fi
    if [ -e $out/share/applications/DashBeam.desktop ]; then
      substituteInPlace $out/share/applications/DashBeam.desktop \
        --replace-fail "Exec=DashBeam" "Exec=dashbeam-gui" \
        --replace-fail "Icon=DashBeam" "Icon=dashbeam"
      mv $out/share/applications/DashBeam.desktop $out/share/applications/dashbeam.desktop
    fi
    for dir in $out/share/icons/hicolor/*/apps; do
      if [ -e "$dir/DashBeam.png" ]; then
        mv "$dir/DashBeam.png" "$dir/dashbeam.png"
      fi
    done
  '';

  # The test suite starts real child processes and dials real iroh relays.
  doCheck = false;

  passthru = {
    cli = dashbeam-cli;
    updateScript = nix-update-script {
      extraArgs = [
        "--version-regex=v?([0-9].*)"
        "--subpackage"
        "cli"
      ];
    };
  };

  meta = commonMeta // {
    description = "P2P file transfer desktop app with NAT hole punching";
    mainProgram = "dashbeam-gui";
  };
})
