{
  lib,
  buildGo127Module,
  fetchFromGitHub,
  copyDesktopItems,
  makeDesktopItem,
  wrapGAppsHook4,
  imagemagick,
  cairo,
  fontconfig,
  gdk-pixbuf,
  glib,
  gsettings-desktop-schemas,
  gtk4,
  gtk4-layer-shell,
  harfbuzz,
  hicolor-icon-theme,
  libepoxy,
  libglvnd,
  pango,
  poppler_gi,
  vulkan-loader,
  versionCheckHook,
  nix-update-script,
}:

buildGo127Module (finalAttrs: {
  pname = "arcmd";
  version = "1.0.4";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "Ciao1019";
    repo = "ArcMD";
    tag = "v${finalAttrs.version}";
    hash = "sha256-tpgz0VY+SJqC5L//RbKOqjMUK8OgunnkCtlmWNe+rUw=";
  };

  vendorHash = "sha256-WFNhP+8XYi/dWd7/y0gVJXS7N1xp3urer+FMCaxi8gk=";

  env.CGO_ENABLED = 0;

  subPackages = [ "cmd/arcmd" ];

  tags = [
    "mygo_nodownload"
    "mygo_noinspector"
  ];

  ldflags = [
    "-s"
    "-w"
    "-X github.com/egoist/mygo.production=1"
    "-X github.com/egoist/mygo.packageName=ArcMD"
    "-X github.com/egoist/mygo.packageVersion=${finalAttrs.version}"
    "-X github.com/egoist/mygo.packageIdentifier=com.cizai.arcmd"
    "-X github.com/egoist/mygo.packageFileExtensions=md,markdown,mdx,arcmd,excalidraw,pdf,epub,html,htm,mdz"
  ];

  nativeBuildInputs = [
    copyDesktopItems
    imagemagick
    wrapGAppsHook4
  ];

  buildInputs = [
    gsettings-desktop-schemas
    gtk4
    hicolor-icon-theme
  ];

  desktopItems = [
    (makeDesktopItem {
      name = "arcmd";
      desktopName = "ArcMD";
      comment = "Native Markdown and rich-text editor";
      exec = "arcmd %U";
      icon = "arcmd";
      categories = [ "Office" ];
      startupWMClass = "arcmd";
      terminal = false;
      mimeTypes = [
        "text/markdown"
        "application/x-arcmd"
        "application/vnd.excalidraw+json"
        "application/pdf"
        "application/epub+zip"
        "text/html"
        "application/vnd.mdzip"
      ];
    })
  ];

  # Wrap $out/libexec/arcmd instead of renaming $out/bin/arcmd to .arcmd-wrapped,
  # because mygo passes filepath.Base(os.Executable()) to g_set_prgname (Wayland app_id).
  dontWrapGApps = true;

  postInstall = ''
        install -Dm755 "$out/bin/arcmd" "$out/libexec/arcmd"
        rm "$out/bin/arcmd"

        for size in 256 512; do
          install -d "$out/share/icons/hicolor/''${size}x''${size}/apps"
          magick resources/icon.png -resize "''${size}x''${size}" "$out/share/icons/hicolor/''${size}x''${size}/apps/arcmd.png"
        done

        install -Dm644 /dev/stdin "$out/share/mime/packages/arcmd.xml" <<'EOF'
    <?xml version="1.0" encoding="UTF-8"?>
    <mime-info xmlns="http://www.freedesktop.org/standards/shared-mime-info">
      <mime-type type="application/x-arcmd">
        <comment>ArcMD Document</comment>
        <glob pattern="*.arcmd"/>
      </mime-type>
      <mime-type type="application/vnd.excalidraw+json">
        <comment>Excalidraw Whiteboard</comment>
        <glob pattern="*.excalidraw"/>
      </mime-type>
      <mime-type type="application/vnd.mdzip">
        <comment>MDZip Document</comment>
        <glob pattern="*.mdz"/>
      </mime-type>
    </mime-info>
    EOF
  '';

  preFixup = ''
    gappsWrapperArgs+=(
      --prefix LD_LIBRARY_PATH : "${
        lib.makeLibraryPath [
          cairo
          fontconfig
          gdk-pixbuf
          glib
          gtk4
          gtk4-layer-shell
          harfbuzz
          libepoxy
          libglvnd
          pango
          poppler_gi
          vulkan-loader
        ]
      }"
    )
  '';

  postFixup = ''
    makeWrapper "$out/libexec/arcmd" "$out/bin/arcmd" \
      "''${gappsWrapperArgs[@]}"
  '';

  nativeInstallCheckInputs = [ versionCheckHook ];
  versionCheckKeepEnvironment = [ "HOME" ];
  preVersionCheck = ''
    export HOME=$(mktemp -d)
  '';
  doInstallCheck = true;

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Native Markdown and rich-text editor built with MyGo";
    homepage = "https://arcmd.wl.do";
    changelog = "https://github.com/Ciao1019/ArcMD/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ MinzeKoi ];
    mainProgram = "arcmd";
    platforms = lib.platforms.linux;
  };
})
