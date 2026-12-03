{
  lib,
  rustPlatform,
  fetchFromGitHub,
  pkg-config,
  wrapGAppsHook4,
  aws-lc,
  cacert,
  cairo,
  gdk-pixbuf,
  glib,
  graphene,
  gtk4,
  gtk4-layer-shell,
  libadwaita,
  libssh2,
  openssl,
  pango,
  zlib,
  # Runtime programs WaylandShot calls; they are appended to PATH, so versions the user
  # installed take precedence.
  ffmpeg-headless,
  grim,
  wf-recorder,
  wl-clipboard,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "waylandshot";
  version = "0.1.3";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "vanlueckn";
    repo = "WaylandShot";
    tag = "v${finalAttrs.version}";
    hash = "sha256-YdxyRhggL12TVekhzpiZ5AdVtNQgOIUjXh63lmJgIP4=";
  };

  cargoHash = "sha256-qN5a6yisDnH9Vd7h3B0dCpqOmWfkAw6d2G/V4w140+4=";

  # The repository links with clang + mold (.cargo/config.toml); use the default toolchain.
  postPatch = ''
    sed -i -e '/^linker = "clang"$/d' -e '/fuse-ld=mold/d' .cargo/config.toml
  '';

  nativeBuildInputs = [
    pkg-config
    wrapGAppsHook4
  ];

  buildInputs = [
    # nixpkgs sets AWS_LC_SYS_USE_SYSTEM; aws-lc-sys (rustls crypto) links this one.
    aws-lc
    cairo
    gdk-pixbuf
    glib
    graphene
    gtk4
    gtk4-layer-shell
    libadwaita
    libssh2
    openssl
    pango
    zlib
  ];

  # The HTTP client tests need CA certificates, which the build sandbox does not have.
  nativeCheckInputs = [ cacert ];

  preCheck = ''
    export HOME=$(mktemp -d)
  '';

  postInstall = ''
    id=io.github.vanlueckn.WaylandShot
    install -Dm644 data/$id.desktop -t $out/share/applications
    install -Dm644 data/$id.svg -t $out/share/icons/hicolor/scalable/apps
    install -Dm644 data/$id.metainfo.xml -t $out/share/metainfo
    install -Dm644 data/$id.xml -t $out/share/mime/packages
  '';

  preFixup = ''
    gappsWrapperArgs+=(
      --suffix PATH : ${
        lib.makeBinPath [
          ffmpeg-headless
          grim
          wf-recorder
          wl-clipboard
        ]
      }
    )
  '';

  meta = {
    description = "ShareX-style screenshot, screen recording and upload tool for Wayland";
    homepage = "https://github.com/vanlueckn/WaylandShot";
    changelog = "https://github.com/vanlueckn/WaylandShot/blob/v${finalAttrs.version}/CHANGELOG.md";
    license = lib.licenses.mit;
    mainProgram = "waylandshot";
    maintainers = with lib.maintainers; [ vanlueckn ];
    platforms = lib.platforms.linux;
  };
})
