{
  lib,
  stdenv,
  fetchFromGitHub,
  pkg-config,
  cmake,
  wrapGAppsHook3,
  autoPatchelfHook,
  installShellFiles,
  versionCheckHook,
  alsa-lib,
  pipewire,
  libpulseaudio,
  alsa-plugins,
  dbus,
  fontconfig,
  freetype,
  vulkan-loader,
  wayland,
  sqlite,
  libxkbcommon,
  libxcb,
  libx11,
  libxcursor,
  libxi,
  webkitgtk_4_1,
  glib-networking,
  gsettings-desktop-schemas,
  gst_all_1,
  symlinkJoin,
  writeShellScript,
  nix-update-script,
  writableTmpDirAsHomeHook,
  apple-sdk_15,
  rustPackages_1_100,
  cacert,
}:

let
  # ALSA loads plugins from a single directory, so PipeWire's and alsa-plugins' are merged into one.
  alsaPluginDir = symlinkJoin {
    name = "sonora-alsa-plugins";
    paths = [
      "${pipewire}/lib/alsa-lib"
      "${alsa-plugins}/lib/alsa-lib"
    ];
  };

  # Soloist is an optional unfree binary that Sonora downloads at runtime, so it is started through the Nix
  # loader with the libraries it expects.
  soloistLauncher = writeShellScript "sonora-soloist" ''
    # Supply client.conf for Soloist's preflight when there are no host overrides.
    if [[ $HOME && ! -v PIPEWIRE_CONFIG_DIR && ! -v PIPEWIRE_CONFIG_PREFIX && ! -v PIPEWIRE_CONFIG_NAME ]]; then
      for config in "''${XDG_CONFIG_HOME:-$HOME/.config}"/pipewire/{client.conf,client.conf.d/*.conf} \
        "$HOME"/.config/pipewire/{client.conf,client.conf.d/*.conf} \
        /{etc,usr/share}/pipewire/{client.conf,client.conf.d/*.conf}; do
        [[ -r $config ]] && break
      done
      [[ -r $config ]] || export PIPEWIRE_CONFIG_DIR=${pipewire}/share/pipewire
    fi
    exec ${stdenv.cc.bintools.dynamicLinker} \
      --library-path ${
        lib.makeLibraryPath [
          stdenv.cc.cc.lib
          pipewire
          libpulseaudio
        ]
      } "$@"
  '';
in
# Sonora uses std::mem::DropGuard, stabilized in Rust 1.100
rustPackages_1_100.rustPlatform.buildRustPackage (finalAttrs: {
  __structuredAttrs = true;
  # Required due to tests
  __darwinAllowLocalNetworking = true;

  pname = "sonora";
  version = "0.55.0";
  src = fetchFromGitHub {
    owner = "sonorahq";
    repo = "sonora";
    tag = "v${finalAttrs.version}";
    hash = "sha256-L1UvO9KG1MIkznoli/XjqzmhGR1q7jWBUgT809snOHA=";
  };

  cargoHash = "sha256-42CTkYVuYaNbOxbJxpizVdXv5rkDwPgi3z3SEay3glI=";

  env = lib.optionalAttrs stdenv.hostPlatform.isLinux {
    SONORA_SOLOIST_LAUNCHER = soloistLauncher;
  };

  nativeBuildInputs = [
    cmake
    pkg-config
    installShellFiles
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [
    autoPatchelfHook
    wrapGAppsHook3
  ];

  buildInputs = [
    sqlite
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [
    alsa-lib
    dbus
    fontconfig
    freetype
    libxkbcommon
    libxcb
    libx11
    libxcursor
    libxi
    stdenv.cc.cc.lib
    # TLS for WebKit
    glib-networking
    gsettings-desktop-schemas
    # WebKit needs gstreamer and its plugins in order to display pages with media
    gst_all_1.gstreamer
    gst_all_1.gst-plugins-base
    gst_all_1.gst-plugins-good
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [
    apple-sdk_15
  ];

  runtimeDependencies = lib.optionals stdenv.hostPlatform.isLinux [
    vulkan-loader
    wayland
    webkitgtk_4_1
  ];

  nativeCheckInputs = [
    writableTmpDirAsHomeHook
    cacert
  ];

  cargoBuildFlags = [ "--package=sonora" ];

  # Required on darwin because we don't have access to the proprietary Metal shader compiler.
  buildFeatures = lib.optionals stdenv.hostPlatform.isDarwin [ "runtime-shaders" ];

  postPatch =
    # gpui_platform_apple's build script looks for gpui at ../gpui, but the vendored directory has the version in its name.
    lib.optionalString stdenv.hostPlatform.isDarwin ''
      substituteInPlace $cargoDepsCopy/*/gpui_platform_apple-*/build.rs \
        --replace-fail '"../gpui"' 'concat!("../gpui-", env!("CARGO_PKG_VERSION"))'
    '';

  postInstall =
    let
      licenseDir =
        if stdenv.hostPlatform.isDarwin then
          "$out/Applications/Sonora.app/Contents/Resources"
        else
          "$out/share/licenses/sonora";
    in
    lib.optionalString stdenv.hostPlatform.isLinux ''
      install -Dm644 assets/linux/sonora.desktop $out/share/applications/sonora.desktop
      install -Dm644 assets/linux/sonora.svg $out/share/icons/hicolor/scalable/apps/sonora.svg
      for icon in assets/linux/icons/hicolor/*/apps/sonora.png; do
        size="$(basename "$(dirname "$(dirname "$icon")")")"
        install -Dm644 "$icon" "$out/share/icons/hicolor/$size/apps/sonora.png"
      done
    ''
    + lib.optionalString stdenv.hostPlatform.isDarwin ''
      app="$out/Applications/Sonora.app/Contents"
      mkdir -p "$app/MacOS"
      mv "$out/bin/sonora" "$app/MacOS/sonora"
      ln -s "$app/MacOS/sonora" "$out/bin/sonora"
      substitute assets/macos/Info.plist "$app/Info.plist" \
        --replace-fail @VERSION@ ${finalAttrs.version}
      install -Dm644 -t "$app/Resources" assets/macos/sonora.icns assets/macos/Assets.car
    ''
    + ''
      bash scripts/install-licenses.sh "${licenseDir}"
    ''
    + lib.optionalString (stdenv.buildPlatform.canExecute stdenv.hostPlatform) ''
      installShellCompletion --cmd sonora \
        --bash <("$out/bin/sonora" completions bash) \
        --zsh <("$out/bin/sonora" completions zsh) \
        --fish <("$out/bin/sonora" completions fish)
    '';

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;

  preFixup = lib.optionalString stdenv.hostPlatform.isLinux ''
    gappsWrapperArgs+=(--set ALSA_PLUGIN_DIR ${alsaPluginDir})
  '';

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Native, familiar music streaming client";
    homepage = "https://sonorahq.org";
    changelog = "https://github.com/sonorahq/sonora/releases/tag/v${finalAttrs.version}";
    license = with lib.licenses; [
      gpl3Plus
      ofl
      isc
      mit
      asl20
      cc-by-40
      cc-by-sa-40
      cc0
      bsd3
    ];
    maintainers = with lib.maintainers; [
      nolight132
      Ra77a3l3-jar
    ];
    mainProgram = "sonora";
    platforms = lib.platforms.linux ++ lib.platforms.darwin;
  };
})
