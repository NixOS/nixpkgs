{
  lib,
  rustPlatform,
  fetchFromGitHub,
  wrapGAppsHook4,
  pkg-config,
  fuse3,
  glib,
  gtk4,
  hicolor-icon-theme,
  libadwaita,
  oniguruma,
  pango,
  webkitgtk_6_0,
  nix-update-script,
  nixosTests,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "oku";
  version = "0.1.1";

  src = fetchFromGitHub {
    owner = "okubrowser";
    repo = "oku";
    tag = "v${finalAttrs.version}";
    hash = "sha256-utbey8DFXUWU6u2H2unNjCHE3/bwhPdrxAOApC+unGA=";
  };

  # Avoiding optimizations for reproducibility
  prePatch = ''
    substituteInPlace .cargo/config.toml \
      --replace-fail '"-C", "target-cpu=native", ' ""
  '';

  cargoHash = "sha256-rwf9jdr+RDpUcTEG7Xhpph0zuyz6tdFx6hWEZRuxkTY=";

  nativeBuildInputs = [
    wrapGAppsHook4
    pkg-config
  ];

  buildInputs = [
    fuse3
    glib
    gtk4
    hicolor-icon-theme
    libadwaita
    oniguruma
    pango
    webkitgtk_6_0
  ];

  # use system oniguruma since the bundled one fails to build with gcc15
  env.RUSTONIG_SYSTEM_LIBONIG = 1;

  # the program expects icons to be installed but the
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
<<<<<<< HEAD
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  # program does not install them itself
  postInstall = ''
    mkdir -p $out/share/icons
    cp -r ${finalAttrs.src}/data/hicolor $out/share/icons
<<<<<<< HEAD
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
  # program does not install them itself, nor its
  # desktop entry and AppStream metainfo
  postInstall = ''
    mkdir -p $out/share/icons
    cp -r ${finalAttrs.src}/data/hicolor $out/share/icons
    install -Dm644 data/io.github.OkuBrowser.oku.desktop -t $out/share/applications
    install -Dm644 data/io.github.OkuBrowser.oku.metainfo.xml -t $out/share/metainfo
<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
  # program does not install them itself
  postInstall = ''
    mkdir -p $out/share/icons
    cp -r ${finalAttrs.src}/data/hicolor $out/share/icons
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  '';

  passthru = {
    updateScript = nix-update-script { };
    tests = { inherit (nixosTests) oku; };
  };

  meta = {
    description = "Browser for the Oku Network and Peer-to-peer sites";
    homepage = "https://github.com/okubrowser/oku";
    changelog = "https://github.com/OkuBrowser/oku/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.agpl3Plus;
    maintainers = with lib.maintainers; [ ethancedwards8 ];
    teams = with lib.teams; [ ngi ];
    mainProgram = "oku";
    platforms = lib.platforms.linux;
  };
})
