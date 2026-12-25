{
  lib,
  stdenv,
  rustPlatform,
  fetchFromGitHub,
  cargo-tauri,
  alsa-lib,
  dbus,
  glib-networking,
  libayatana-appindicator,
  libsoup_3,
  openssl,
  pcsclite,
  perl,
  pkg-config,
  udev,
  webkitgtk_4_1,
  wrapGAppsHook4,
  sqlite,
  ratspeak-core,
  python3,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "ratspeak";
  version = "2.0.2";
  __structuredAttrs = true;

  srcs = [
    (fetchFromGitHub {
      name = "ratspeak";
      owner = "ratspeak";
      repo = "Ratspeak";
      tag = "v${finalAttrs.version}";
      hash = "sha256-iu5bXZz7j+Vqe1hGJuXtzYUIf0spkvwjb+LGYoEwfjM=";
    })
  ]
  # ratspeak-core and the protocol crates are path dependencies resolved from
  # sibling checkouts.
  ++ ratspeak-core.host.srcs;

  sourceRoot = "ratspeak";

  cargoHash = "sha256-YwrV5Z7tJvSUS0iQ5R8uf4i98gAiPu3pgIje7allWRs=";
  cargoRoot = "src-tauri";
  buildAndTestSubdir = finalAttrs.cargoRoot;

  nativeBuildInputs = [
    cargo-tauri.hook
    perl
    pkg-config
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [ wrapGAppsHook4 ];

  buildInputs = [
    sqlite
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [
    alsa-lib
    dbus
    glib-networking
    libayatana-appindicator
    libsoup_3
    openssl
    pcsclite
    udev
    webkitgtk_4_1
  ];

  # The dashboard ships modular CSS; the app serves the concatenated file.
  preBuild = ''
    bash dashboard/build-css.sh
  '';

  # The tray icon library is dlopened at runtime, not linked. Ratspeak Core is
  # started from PATH.
  preFixup = lib.optionalString stdenv.hostPlatform.isLinux ''
    gappsWrapperArgs+=(
      --prefix LD_LIBRARY_PATH : ${lib.makeLibraryPath [ libayatana-appindicator ]}
      --prefix PATH : ${lib.makeBinPath [ ratspeak-core ]}
    )
  '';

  # The standalone_lock tests take the lock from a python3 process.
  nativeCheckInputs = [ python3 ];

  passthru.updateScript = ./update.sh;

  meta = {
    description = "Reticulum and LXMF client with messaging, file sharing, voice calls and LoRa support";
    homepage = "https://github.com/ratspeak/Ratspeak";
    changelog = "https://github.com/ratspeak/Ratspeak/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.reticulum;
    maintainers = with lib.maintainers; [ eldios ];
    platforms = lib.platforms.linux;
    mainProgram = "ratspeak";
  };
})
