{
  lib,
  rustPlatform,
  fetchFromGitLab,
  pkg-config,
  wrapGAppsHook4,
  gtk4,
  libadwaita,
  glib,
  cairo,
  pango,
  git,
  openssl,
  nix-update-script,
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
=======
  oniguruma,
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  oniguruma,
=======
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
}:

rustPlatform.buildRustPackage rec {
  pname = "gitpulsar";
  version = "1.4.0";

  __structuredAttrs = true;

  src = fetchFromGitLab {
    owner = "ilshat-apps";
    repo = "gitpulsar";
    tag = "v${version}";
    hash = "sha256-+b6zpTw9m8VSTLeNIx02VBJVVosgmqAy69rnUaIUATY=";
  };

  cargoHash = "sha256-68YPufrOqhqfRWvrgz5MOqpfeSsynVyHy9gjlIIqdT0=";

  nativeBuildInputs = [
    pkg-config
    wrapGAppsHook4
  ];

  buildInputs = [
    gtk4
    libadwaita
    glib
    cairo
    pango
    openssl
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
=======
    oniguruma
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    oniguruma
=======
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  ];

  doCheck = false;

  postInstall = ''
    install -Dm644 data/io.gitlab.ilshat_apps.gitpulsar.desktop $out/share/applications/io.gitlab.ilshat_apps.gitpulsar.desktop
    install -Dm644 data/io.gitlab.ilshat_apps.gitpulsar.metainfo.xml $out/share/metainfo/io.gitlab.ilshat_apps.gitpulsar.metainfo.xml
    install -Dm644 data/icons/hicolor/scalable/apps/io.gitlab.ilshat_apps.gitpulsar.svg $out/share/icons/hicolor/scalable/apps/io.gitlab.ilshat_apps.gitpulsar.svg

    for icon in data/icons/hicolor/scalable/actions/*.svg; do
      install -Dm644 "$icon" "$out/share/icons/hicolor/scalable/actions/$(basename "$icon")"
    done
  '';

  preFixup = ''
    gappsWrapperArgs+=(
      --prefix PATH : "${lib.makeBinPath [ git ]}"
    )
  '';

<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
<<<<<<< HEAD
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  # libgit2-sys 0.17 needs libgit2 1.8, nixpkgs has 1.9: use the bundled copy
  preBuild = ''
    export LIBGIT2_NO_VENDOR=0
  '';

<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Fast, native Git client for GNOME";
    homepage = "https://gitlab.com/ilshat-apps/gitpulsar";
    license = lib.licenses.gpl3Plus;
    maintainers = with lib.maintainers; [ rachalaraj ];
    mainProgram = "gitpulsar-gtk";
  };
}
