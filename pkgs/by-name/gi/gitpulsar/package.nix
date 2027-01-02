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
  oniguruma,
}:

rustPlatform.buildRustPackage rec {
  pname = "gitpulsar";
  version = "1.5.0";

  __structuredAttrs = true;

  src = fetchFromGitLab {
    owner = "ilshat-apps";
    repo = "gitpulsar";
    tag = "v${version}";
    hash = "sha256-2cKeMzw9dJJL4+Sw0py+kVh/aFMxHNlsXu7xP5SUHVo=";
  };

  cargoHash = "sha256-e60zjwGQDICgWh8l4QiSTJJ8uvvgqcv6XbjiHzjcWdg=";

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
    oniguruma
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

  # libgit2-sys 0.17 needs libgit2 1.8, nixpkgs has 1.9: use the bundled copy
  preBuild = ''
    export LIBGIT2_NO_VENDOR=0
  '';

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Fast, native Git client for GNOME";
    homepage = "https://gitlab.com/ilshat-apps/gitpulsar";
    license = lib.licenses.gpl3Plus;
    maintainers = with lib.maintainers; [ rachalaraj ];
    mainProgram = "gitpulsar-gtk";
  };
}
