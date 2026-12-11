{
  lib,
  stdenvNoCC,
  fetchurl,
  dpkg,
  makeWrapper,
  electron,
  libayatana-appindicator,
  asar,
  _7zz,
}:
let
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
<<<<<<< HEAD
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  version = "5.129.0";

  linuxSrc = fetchurl {
    url = "https://desktop.app.music.yandex.net/stable/Yandex_Music_amd64_${version}.deb";
    hash = "sha256-5IyDdmXUwwBWrJhvEgM7KtkKqDfwrLZCudqOF8WVVog=";
<<<<<<< HEAD
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
  version = "5.131.0";

  linuxSrc = fetchurl {
    url = "https://desktop.app.music.yandex.net/stable/Yandex_Music_amd64_${version}.deb";
    hash = "sha256-7dr0g4Ylw8BmO1hsyrtxNoomt3GGq6Fh3bAnXK/6EVM=";
<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
  version = "5.129.0";

  linuxSrc = fetchurl {
    url = "https://desktop.app.music.yandex.net/stable/Yandex_Music_amd64_${version}.deb";
    hash = "sha256-5IyDdmXUwwBWrJhvEgM7KtkKqDfwrLZCudqOF8WVVog=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  darwinSrc = fetchurl {
    url = "https://desktop.app.music.yandex.net/stable/Yandex_Music_universal_${version}.dmg";
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-Pyb+IlnMCkAfDnQShh5b7vK31HEQ2IPFAMfiZmy1mAM=";
=======
<<<<<<< HEAD
    hash = "sha256-Pyb+IlnMCkAfDnQShh5b7vK31HEQ2IPFAMfiZmy1mAM=";
=======
    hash = "sha256-c6sCfK8Dj40mPCCan4bFdjIw35vYYfPVwJbmmZR/a2c=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-c6sCfK8Dj40mPCCan4bFdjIw35vYYfPVwJbmmZR/a2c=";
=======
    hash = "sha256-Pyb+IlnMCkAfDnQShh5b7vK31HEQ2IPFAMfiZmy1mAM=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };
in
stdenvNoCC.mkDerivation {
  pname = "yandex-music";
  inherit version;

  src = if stdenvNoCC.hostPlatform.isDarwin then darwinSrc else linuxSrc;

  nativeBuildInputs =
    if stdenvNoCC.hostPlatform.isDarwin then
      [ _7zz ]
    else
      [
        dpkg
        makeWrapper
        asar
      ];

  dontConfigure = true;

  sourceRoot = ".";

  unpackPhase =
    if stdenvNoCC.hostPlatform.isDarwin then
      ''
        runHook preUnpack
        7zz x -snld "-xr!*:com.apple.*" $src
        runHook postUnpack
      ''
    else
      ''
        runHook preUnpack
        dpkg-deb -x $src .
        runHook postUnpack
      '';

  buildPhase = lib.optionalString stdenvNoCC.hostPlatform.isLinux ''
    runHook preBuild

    asar extract opt/Яндекс\ Музыка/resources/app.asar app

    # Fix tray icon by providing assets from the host electron
    substituteInPlace app/index.js \
      --replace-warn "process.resourcesPath" "require('path').join(__dirname, '..')"

    asar pack app app.asar

    runHook postBuild
  '';

  installPhase =
    if stdenvNoCC.hostPlatform.isDarwin then
      ''
        runHook preInstall

        mkdir -p $out/Applications
        cp -r "Яндекс Музыка.app" "$out/Applications/Yandex Music.app"

        runHook postInstall
      ''
    else
      ''
        runHook preInstall

        mkdir -p $out/bin $out/share/yandex-music
        install -Dm644 app.asar $out/share/yandex-music/app.asar
        cp -r opt/Яндекс\ Музыка/resources/assets $out/share/yandex-music/assets

        cp -r usr/share/applications $out/share/
        cp -r usr/share/icons $out/share/

        mv $out/share/applications/yandexmusic.desktop $out/share/applications/yandex-music.desktop

        substituteInPlace $out/share/applications/yandex-music.desktop \
          --replace-fail "/opt/Яндекс Музыка/yandexmusic" "$out/bin/yandex-music" \
          --replace-fail "Name=Яндекс Музыка" "Name=Yandex Music" \
          --replace-fail "StartupWMClass=Яндекс Музыка" "StartupWMClass=yandexmusic"

        makeWrapper ${electron}/bin/electron $out/bin/yandex-music \
          --run 'if [ -d "$HOME/.config/yandex-music" ] && [ ! -d "$HOME/.config/YandexMusic" ]; then mv "$HOME/.config/yandex-music" "$HOME/.config/YandexMusic"; fi' \
          --prefix LD_LIBRARY_PATH : "${lib.makeLibraryPath [ libayatana-appindicator ]}" \
          --add-flags "$out/share/yandex-music/app.asar" \
          --add-flags "\''${NIXOS_OZONE_WL:+\''${WAYLAND_DISPLAY:+--ozone-platform-hint=auto --enable-features=WaylandWindowDecorations}}"

        runHook postInstall
      '';

  passthru.updateScript = ./update.sh;

  meta = {
    description = "Personal recommendations, selections for any occasion and new music";
    homepage = "https://music.yandex.com/";
    downloadPage = "https://music.yandex.com/download/";
    license = lib.licenses.unfree;
    maintainers = with lib.maintainers; [
      shved
      ndenissov
    ];
    # Do not inherit electron.meta.platforms:
    # - Linux: source is amd64 deb; pure JS app.asar runs on x86_64/aarch64 host electron.
    #   Remaining electron platforms (32-bit, riscv, mips, etc.) are unsupported.
    # - Darwin: uses standalone dmg with bundled runtime, bypassing nixpkgs electron.
    platforms = [
      "x86_64-linux"
      "aarch64-linux"
      "aarch64-darwin"
    ];
    mainProgram = if stdenvNoCC.hostPlatform.isDarwin then "Yandex Music" else "yandex-music";
  };
}
