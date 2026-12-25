{
  lib,
  stdenv,
  fetchurl,
  autoPatchelfHook,
  copyDesktopItems,
  makeDesktopItem,
  makeWrapper,
  dbus,
  fontconfig,
  glib,
  libglvnd,
  libx11,
  libxcb,
  libxcursor,
  libxi,
  libxkbcommon,
  libxrender,
  python3,
  wayland,
  xdg-utils,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "md-viewer";
  version = "0.3.22";

  src = fetchurl {
    url = "https://github.com/aydiler/md-viewer/releases/download/v${finalAttrs.version}/md-viewer-${finalAttrs.version}-linux-x86_64.tar.gz";
    hash = "sha256-0O3/ySl7IEXvjUYT1Hzm1IX2NGeximB1QKAy2Ez1LY0=";
  };

  sourceRoot = ".";

  strictDeps = true;
  __structuredAttrs = true;

  nativeBuildInputs = [
    autoPatchelfHook
    copyDesktopItems
    makeWrapper
  ];

  buildInputs = [ stdenv.cc.cc.lib ];

  dontBuild = true;

  installPhase = ''
    runHook preInstall

    install -Dm755 md-viewer "$out/bin/md-viewer"
    install -Dm644 -t "$out/share/licenses/${finalAttrs.pname}" LICENSE THIRD_PARTY_NOTICES

    runHook postInstall
  '';

  postFixup = ''
    wrapProgram "$out/bin/md-viewer" \
      --prefix LD_LIBRARY_PATH : ${
        lib.makeLibraryPath [
          dbus
          fontconfig
          libglvnd
          libx11
          libxcb
          libxcursor
          libxi
          libxkbcommon
          libxrender
          wayland
        ]
      } \
      --prefix PATH : ${
        lib.makeBinPath [
          glib
          (python3.withPackages (ps: [ ps.tkinter ]))
          xdg-utils
        ]
      }
  '';

  desktopItems = [
    (makeDesktopItem {
      name = "md-viewer";
      desktopName = "Markdown Viewer";
      comment = "Open and preview Markdown files";
      exec = "md-viewer %f";
      icon = "text-markdown";
      categories = [
        "Utility"
        "TextTools"
      ];
      mimeTypes = [ "text/markdown" ];
    })
  ];

  passthru.updateScript = ./update.sh;

  meta = {
    description = "Desktop Markdown viewer with live reload, LaTeX math, and Mermaid diagrams";
    homepage = "https://github.com/aydiler/md-viewer";
    changelog = "https://github.com/aydiler/md-viewer/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.mit;
    maintainers = [ lib.maintainers.JakeHPark ];
    mainProgram = "md-viewer";
    platforms = [ "x86_64-linux" ];
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
  };
})
