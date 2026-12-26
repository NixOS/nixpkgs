{
  lib,
  stdenv,
  fetchurl,
  dpkg,
  undmg,
  autoPatchelfHook,
  patchelfUnstable,
  wrapGAppsHook3,
  alsa-lib,
  gtk3,
  pango,
  harfbuzz,
  gdk-pixbuf,
  cairo,
  glib,
  dbus,
  webkitgtk_4_1,
  atk,
  libsoup_3,
  openssl_3_5,
  libayatana-appindicator,
  libpulseaudio,
}:

let
  pname = "github-copilot-app";
  version = "1.6.2";

  sources = {
    x86_64-linux = fetchurl {
      url = "https://github.com/github/app/releases/download/v${version}/GitHub-Copilot-linux-x64.deb";
      hash = "sha256-lUgIqFGYnVYt2yOjRhKm7NUYlPRgFA1gEt1ZKUj2MRs=";
    };
    aarch64-linux = fetchurl {
      url = "https://github.com/github/app/releases/download/v${version}/GitHub-Copilot-linux-arm64.deb";
      hash = "sha256-vzCrBofMKuPGiQXWqLIDxk/822YgIejfxoi+oJS16Yk=";
    };
    aarch64-darwin = fetchurl {
      url = "https://github.com/github/app/releases/download/v${version}/GitHub-Copilot-darwin-arm64.dmg";
      hash = "sha256-OspWidvc/9rsHzpNvXZU+QM2ZLeblb0LUoxrFoZgiQI=";
    };
  };

  src =
    sources.${stdenv.hostPlatform.system}
      or (throw "Unsupported system: ${stdenv.hostPlatform.system}");
in
stdenv.mkDerivation {
  inherit pname version src;

  nativeBuildInputs =
    lib.optionals stdenv.hostPlatform.isLinux [
      dpkg
      autoPatchelfHook
      patchelfUnstable
      wrapGAppsHook3
    ]
    ++ lib.optionals stdenv.hostPlatform.isDarwin [
      undmg
    ];

  buildInputs = lib.optionals stdenv.hostPlatform.isLinux [
    alsa-lib
    gtk3
    pango
    harfbuzz
    gdk-pixbuf
    cairo
    glib
    dbus
    webkitgtk_4_1
    atk
    libsoup_3
    openssl_3_5
    libayatana-appindicator
    libpulseaudio
    stdenv.cc.cc.lib
  ];

  runtimeDependencies = lib.optionals stdenv.hostPlatform.isLinux [
    libayatana-appindicator
  ];

  # Microsoft.AI.Foundry.Local.Core.so dlopen()s libssl; its RUNPATH is only $ORIGIN,
  # and autoPatchelf replaces it, so re-add $ORIGIN for the bundled libonnxruntime.so.
  appendRunpaths = lib.optionals stdenv.hostPlatform.isLinux [
    "$ORIGIN"
    "${lib.getLib openssl_3_5}/lib"
  ];

  dontStrip = true;
  strictDeps = true;
  __structuredAttrs = true;

  unpackCmd = if stdenv.hostPlatform.isDarwin then "undmg $curSrc" else "dpkg-deb -x $curSrc .";
  sourceRoot = ".";

  installPhase = ''
    runHook preInstall
  ''
  + (
    if stdenv.hostPlatform.isDarwin then
      ''
        mkdir -p $out/Applications
        cp -r *.app $out/Applications/

        mkdir -p $out/bin
        ln -s "$out/Applications/"*.app/Contents/MacOS/git-credential-copilot "$out"/bin/git-credential-copilot
        ln -s "$out/Applications/"*.app/Contents/MacOS/github "$out"/bin/github-copilot-app
      ''
    else
      ''
        mkdir -p $out/bin $out/share $out/lib

        cp -r usr/share/* $out/share/
        cp -r usr/lib/* $out/lib/

        # The bundled libonnxruntime.so has the SONAME libonnxruntime.so.1, but upstream
        # only ships the unversioned file name, so add the missing symlink that
        # libfoundry_local.so and the dynamic linker look up.
        ln -sf libonnxruntime.so "$out/lib/GitHub Copilot/libonnxruntime.so.1"

        # Rename the main executable from github to github-copilot-app to avoid conflicts
        mv usr/bin/github $out/bin/github-copilot-app
        cp usr/bin/git-credential-copilot $out/bin/

        # Rename desktop file to match the executable/app_id for Wayland icon lookup
        mv "$out/share/applications/GitHub Copilot.desktop" "$out/share/applications/github-copilot-app.desktop"

        # Update desktop file to use the new executable name
        substituteInPlace "$out/share/applications/github-copilot-app.desktop" \
          --replace-fail "Exec=github" "Exec=github-copilot-app" \
          --replace-fail "StartupWMClass=github" "StartupWMClass=github-copilot-app"
      ''
  )
  + ''
    runHook postInstall
  '';

  passthru = {
    inherit sources;
    updateScript = ./update.sh;
  };

  meta = {
    description = "Agent-native desktop experience for GitHub repositories";
    homepage = "https://github.com/github/app";
    license = lib.licenses.unfree;
    maintainers = with lib.maintainers; [ rachalaraj ];
    mainProgram = "github-copilot-app";
    platforms = lib.attrNames sources;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
  };
}
