{
  lib,
  buildGoModule,
  buildNpmPackage,
  fetchFromGitHub,
  pkg-config,
  wrapGAppsHook3,
  gtk3,
  webkitgtk_4_1,
  gtk-layer-shell,
  linux-pam,
  wayland,
  libx11,
  glib-networking,
}:

let
  version = "1.2.3";

  src = fetchFromGitHub {
    owner = "chrisfair";
    repo = "wscreensavers";
    tag = "v${version}";
    hash = "sha256-FWz2MLbfziAYMozPvpWsAuWKSEbRSFWyjsXhXgpvcJk=";
  };

  frontend = buildNpmPackage {
    pname = "wscreensavers-frontend";
    inherit version src;

    sourceRoot = "${src.name}/frontend";

    npmDepsHash = "sha256-cdpR/mxgldLRe7cBc0kEzbHix1gZR+WlSIcxFMrfLJI=";

    installPhase = ''
      runHook preInstall
      cp -r dist $out
      runHook postInstall
    '';
  };
in
buildGoModule (finalAttrs: {
  pname = "wscreensavers";
  inherit version src;

  vendorHash = "sha256-FA+fdXwY/ZW1qRcK4gTDLWJeHgah4SZU04YBItSjFDQ=";

  subPackages = [ "." ];

  tags = [
    "gtk3"
    "desktop"
    "production"
    "webkit2_41"
  ];

  ldflags = [
    "-s"
    "-w"
  ];

  # Unit tests require GTK/display tooling unavailable in the build sandbox.
  doCheck = false;

  nativeBuildInputs = [
    pkg-config
    wrapGAppsHook3
  ];

  buildInputs = [
    gtk3
    webkitgtk_4_1
    gtk-layer-shell
    linux-pam
    wayland
    libx11
    glib-networking
  ];

  # Satisfy //go:embed all:frontend/dist during the go-modules FOD step,
  # and relax patch-level Go directive so go_1_27 builds cleanly when
  # nixpkgs trails the latest Go point release by a few days.
  postPatch = ''
    substituteInPlace go.mod \
      --replace-quiet "go 1.27.5" "go 1.27.0"
    mkdir -p frontend/dist
    touch frontend/dist/.placeholder
  '';

  preBuild = ''
    rm -rf frontend/dist
    cp -r ${frontend} frontend/dist
  '';

  postInstall = ''
    install -Dm644 wscreensavers.desktop $out/share/applications/wscreensavers.desktop
    install -Dm644 wscreensavers.svg $out/share/icons/hicolor/scalable/apps/wscreensavers.svg
    install -Dm644 wscreensavers.1 $out/share/man/man1/wscreensavers.1
    install -Dm644 wscreensavers.service $out/lib/systemd/user/wscreensavers.service
    substituteInPlace $out/lib/systemd/user/wscreensavers.service \
      --replace-fail "ExecStart=wscreensavers --daemon" "ExecStart=$out/bin/wscreensavers --daemon"
    install -Dm644 nag $out/share/wscreensavers/nag
    mkdir -p $out/share/wscreensavers/noctalia-plugins/wscreensavers
    cp -r noctalia-plugin/wscreensavers/. $out/share/wscreensavers/noctalia-plugins/wscreensavers/
  '';

  meta = {
    description = "Native Wayland screensaver and live desktop wallpaper suite";
    homepage = "https://github.com/chrisfair/wscreensavers";
    changelog = "https://github.com/chrisfair/wscreensavers/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.gpl3Plus;
    maintainers = [ lib.maintainers.chrisfair ];
    platforms = lib.platforms.linux;
    mainProgram = "wscreensavers";
  };
})
