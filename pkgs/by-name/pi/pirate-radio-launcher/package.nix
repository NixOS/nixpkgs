{
  stdenv,
  lib,
  fetchurl,
  dpkg,
  autoPatchelfHook,
  openssl,
  glib,
  gtk3,
  gdk-pixbuf,
  cairo,
  webkitgtk_4_1,
  libsoup_3,
  nix-update-script,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "pirate-radio-launcher";
  version = "0.14.0";

  src = fetchurl {
    url = "https://github.com/KnockoutCity-Pirate-Radio/PirateRadio-Artifacts/releases/download/launcher-v${finalAttrs.version}/Pirate.Radio.Launcher_${finalAttrs.version}_amd64.deb";
    hash = "sha256-LVQEhQQtiuBvAfXI+PxktREXhIcY79ui7wCoBp+571s=";
  };

  nativeBuildInputs = [
    dpkg
    autoPatchelfHook
  ];

  buildInputs = [
    openssl
    glib
    gtk3
    gdk-pixbuf
    cairo
    webkitgtk_4_1
    libsoup_3
  ];

  strictDeps = true;
  __structuredAttrs = true;

  installPhase = ''
    runHook preInstall

    mkdir $out
    mv usr/* $out

    mv $out/bin/launcher $out/bin/pirate-radio-launcher
    mv $out/share/applications/Pirate\ Radio\ Launcher.desktop $out/share/applications/pirate-radio-launcher.desktop

    for icon in $out/share/icons/hicolor/*/apps/launcher.png; do
      mv "$icon" "$(dirname "$icon")/pirate-radio-launcher.png"
    done
    substituteInPlace $out/share/applications/pirate-radio-launcher.desktop \
      --replace-fail "Exec=launcher" "Exec=pirate-radio-launcher" \
      --replace-fail "StartupWMClass=launcher" "StartupWMClass=pirate-radio-launcher" \
      --replace-fail "Icon=launcher" "Icon=pirate-radio-launcher"

    runHook postInstall
  '';

  passthru.updateScript = nix-update-script {
    extraArgs = [
      "--version-regex"
      "^launcher-v([0-9.]+)$"
    ];
  };

  meta = {
    description = "Unofficial launcher for the game Knockout City";
    homepage = "https://kocity.cc/launcher";
    sourceProvenance = with lib.sourceTypes; [ binaryNativeCode ];
    license = lib.licenses.unfree;
    maintainers = [ lib.maintainers.liamthexpl0rer ];
    mainProgram = "pirate-radio-launcher";
    platforms = [ "x86_64-linux" ];
  };
})
