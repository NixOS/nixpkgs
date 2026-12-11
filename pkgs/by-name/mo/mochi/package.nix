{
  appimageTools,
  fetchurl,
  imagemagick,
  lib,
  makeWrapper,
  stdenv,
  stdenvNoCC,
  libxshmfence,
  undmg,
}:

let
  pname = "mochi";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "26.11.2";
=======
<<<<<<< HEAD
  version = "26.11.2";
=======
  version = "26.12.1";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "26.12.1";
=======
  version = "26.11.2";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  linux = appimageTools.wrapType2 (finalAttrs: {
    inherit pname version meta;

    src = fetchurl {
      url = "https://download.mochi.cards/releases/Mochi-${version}.AppImage";
<<<<<<< HEAD
<<<<<<< HEAD
      hash = "sha256-LVDb5sjTzr/smvLpzvyJ4C16FEEIFDbOLMmp5V4K+vE=";
=======
<<<<<<< HEAD
      hash = "sha256-LVDb5sjTzr/smvLpzvyJ4C16FEEIFDbOLMmp5V4K+vE=";
=======
      hash = "sha256-H4lcpLVq1uDBozTQXqLGbf/BZKpRjlKOXR+hmeHk6pM=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
      hash = "sha256-H4lcpLVq1uDBozTQXqLGbf/BZKpRjlKOXR+hmeHk6pM=";
=======
      hash = "sha256-LVDb5sjTzr/smvLpzvyJ4C16FEEIFDbOLMmp5V4K+vE=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    };

    extraPkgs = pkgs: [ libxshmfence ];

    extraInstallCommands = ''
      install -Dm444 ${finalAttrs.contents}/mochi.desktop -t $out/share/applications/
      ${lib.getExe imagemagick} ${finalAttrs.contents}/mochi.png -resize 512x512 mochi_512.png
      install -Dm444 mochi_512.png $out/share/icons/hicolor/512x512/apps/mochi.png
      substituteInPlace $out/share/applications/mochi.desktop \
        --replace-fail 'Exec=AppRun --no-sandbox' 'Exec=mochi'
    '';

    passthru.updateScript = ./update.sh;
  });

  darwin = stdenv.mkDerivation {
    inherit pname version meta;

    src = fetchurl {
      url = "https://download.mochi.cards/releases/Mochi-${version}-arm64.dmg";
<<<<<<< HEAD
<<<<<<< HEAD
      hash = "sha256-+vNlaTwWw3qIoXM2IV9H8xKtUh46XAVLsDeK24HTDKA=";
=======
<<<<<<< HEAD
      hash = "sha256-+vNlaTwWw3qIoXM2IV9H8xKtUh46XAVLsDeK24HTDKA=";
=======
      hash = "sha256-r7gpqGl11ZBfNWV6PQDrAz5GwyqKgX8ckcUVTM2L6mo=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
      hash = "sha256-r7gpqGl11ZBfNWV6PQDrAz5GwyqKgX8ckcUVTM2L6mo=";
=======
      hash = "sha256-+vNlaTwWw3qIoXM2IV9H8xKtUh46XAVLsDeK24HTDKA=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    };

    sourceRoot = ".";

    nativeBuildInputs = [
      makeWrapper
      undmg
    ];

    installPhase = ''
      runHook preInstall

      mkdir -p $out/{Applications,bin}
      cp -a Mochi.app $out/Applications
      makeWrapper $out/Applications/Mochi.app/Contents/MacOS/Mochi $out/bin/mochi

      runHook postInstall
    '';
  };

  meta = {
    description = "Simple markdown-powered SRS app";
    homepage = "https://mochi.cards/";
    changelog = "https://mochi.cards/changelog.html";
    license = lib.licenses.unfree;
    mainProgram = "mochi";
    sourceProvenance = with lib.sourceTypes; [ binaryNativeCode ];
    maintainers = with lib.maintainers; [
      piotrkwiecinski
      dibenzepin
    ];
    platforms = lib.platforms.linux ++ lib.platforms.darwin;
  };
in
if stdenvNoCC.hostPlatform.isDarwin then darwin else linux
