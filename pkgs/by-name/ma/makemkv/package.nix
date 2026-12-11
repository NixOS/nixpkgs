{
  autoPatchelfHook,
  common-updater-scripts,
  curl,
  expat,
  fetchurl,
  ffmpeg_8,
  lib,
  stdenv,
  qt5,
  openssl,
  pkg-config,
  rubyPackages,
  writeShellApplication,
  zlib,

  withJava ? true,
  jre_headless,
}:
stdenv.mkDerivation (
  finalAttrs:
  let
    inherit (finalAttrs) version;
    # Using two URLs as the first one will break as soon as a new version is released
    srcs.bin = fetchurl {
      urls = [
        "https://www.makemkv.com/download/makemkv-bin-${version}.tar.gz"
        "https://www.makemkv.com/download/old/makemkv-bin-${version}.tar.gz"
      ];
<<<<<<< HEAD
<<<<<<< HEAD
      hash = "sha256-8SZedIdaGG79+7vsdFmmTpaQM1FeU8vE2AXwo3TwoSQ=";
=======
<<<<<<< HEAD
      hash = "sha256-8SZedIdaGG79+7vsdFmmTpaQM1FeU8vE2AXwo3TwoSQ=";
=======
      hash = "sha256-T4udI7ymchGT+vZb6IrPoCUTp6aDy03q+HzxcXDFG3k=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
      hash = "sha256-T4udI7ymchGT+vZb6IrPoCUTp6aDy03q+HzxcXDFG3k=";
=======
      hash = "sha256-8SZedIdaGG79+7vsdFmmTpaQM1FeU8vE2AXwo3TwoSQ=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    };
    srcs.oss = fetchurl {
      urls = [
        "https://www.makemkv.com/download/makemkv-oss-${version}.tar.gz"
        "https://www.makemkv.com/download/old/makemkv-oss-${version}.tar.gz"
      ];
<<<<<<< HEAD
<<<<<<< HEAD
      hash = "sha256-Q1MWstIZ60jIgFJlV63dB2tfXm3lFxQkx2UfnKyVsWE=";
=======
<<<<<<< HEAD
      hash = "sha256-Q1MWstIZ60jIgFJlV63dB2tfXm3lFxQkx2UfnKyVsWE=";
=======
      hash = "sha256-NSEj5HAwskRYF5APRVOUCTXpc0kIMeW64Q3HJJA/MWE=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
      hash = "sha256-NSEj5HAwskRYF5APRVOUCTXpc0kIMeW64Q3HJJA/MWE=";
=======
      hash = "sha256-Q1MWstIZ60jIgFJlV63dB2tfXm3lFxQkx2UfnKyVsWE=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    };
  in
  {
    pname = "makemkv";
<<<<<<< HEAD
<<<<<<< HEAD
    version = "2.0.0";
=======
<<<<<<< HEAD
    version = "2.0.0";
=======
    version = "2.1.0";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    version = "2.1.0";
=======
    version = "2.0.0";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

    srcs = lib.attrValues finalAttrs.passthru.srcs;
    sourceRoot = "makemkv-oss-${version}";
    patches = [
      ./r13y.patch
      # This patch is sourced from NonGuix, licensed GPLv3:
      # https://gitlab.com/nonguix/nonguix/-/blob/2d1f3691546f007c7cd96ae87e4e970fed789182/nongnu/packages/patches/makemkv-app-id.patch
      ./app-id.patch
    ];

    enableParallelBuilding = true;
    nativeBuildInputs = [
      autoPatchelfHook
      pkg-config
      qt5.wrapQtAppsHook
    ];
    buildInputs = [
      expat
      ffmpeg_8
      openssl
      qt5.qtbase
      zlib
    ];
    runtimeDependencies = [ (lib.getLib curl) ];

    qtWrapperArgs =
      let
        binPath = lib.makeBinPath [ jre_headless ];
      in
      lib.optionals withJava [
        "--prefix"
        "PATH"
        ":"
        binPath
      ];

    installPhase = ''
      runHook preInstall

      install -Dm555 -t "$out"/bin                              out/{makemkv,mmccextr,mmgplsrv} \
                                                                ../makemkv-bin-"$version"/bin/amd64/makemkvcon
      install -D     -t "$out"/lib                              out/lib{driveio,makemkv,mmbd}.so.*
      install -D     -t "$out"/share/MakeMKV                    ../makemkv-bin-"$version"/src/share/*
      install -Dm444 -t "$out"/share/applications               ../makemkv-oss-"$version"/makemkvgui/share/makemkv.desktop
      install -Dm444 -t "$out"/share/icons/hicolor/16x16/apps   ../makemkv-oss-"$version"/makemkvgui/share/icons/16x16/*
      install -Dm444 -t "$out"/share/icons/hicolor/32x32/apps   ../makemkv-oss-"$version"/makemkvgui/share/icons/32x32/*
      install -Dm444 -t "$out"/share/icons/hicolor/64x64/apps   ../makemkv-oss-"$version"/makemkvgui/share/icons/64x64/*
      install -Dm444 -t "$out"/share/icons/hicolor/128x128/apps ../makemkv-oss-"$version"/makemkvgui/share/icons/128x128/*
      install -Dm444 -t "$out"/share/icons/hicolor/256x256/apps ../makemkv-oss-"$version"/makemkvgui/share/icons/256x256/*

      runHook postInstall
    '';

    passthru = {
      inherit srcs;
      updateScript = lib.getExe (writeShellApplication {
        name = "update-makemkv";
        runtimeInputs = [
          common-updater-scripts
          curl
          rubyPackages.nokogiri
        ];
        runtimeEnv.oldVersion = version;
        text = ''
          get_version() {
            # shellcheck disable=SC2016
            curl --fail --silent 'https://forum.makemkv.com/forum/viewtopic.php?f=3&t=224' \
              | nokogiri -e 'puts $_.css("head title").first.text.match(/\bMakeMKV (\d+\.\d+\.\d+) /)[1]'
          }
          newVersion=$(get_version)
          if [ "$oldVersion" == "$newVersion" ]; then
            echo "$0: New version same as old version, nothing to do." >&2
            exit
          fi
          update-source-version makemkv "$newVersion" --source-key=passthru.srcs.bin
          update-source-version makemkv "$newVersion" --source-key=passthru.srcs.oss --ignore-same-version
        '';
      });
    };

    meta = {
      description = "Convert blu-ray and dvd to mkv";
      longDescription = ''
        makemkv is a one-click QT application that transcodes an encrypted
        blu-ray or DVD disc into a more portable set of mkv files, preserving
        subtitles, chapter marks, all video and audio tracks.

        Program is time-limited -- it will stop functioning after 60 days. You
        can always download the latest version from makemkv.com that will reset the
        expiration date.
      '';
      sourceProvenance = with lib.sourceTypes; [ binaryNativeCode ];
      license = [
        lib.licenses.unfree
        lib.licenses.lgpl21
      ];
      homepage = "https://makemkv.com";
      platforms = [ "x86_64-linux" ];
      maintainers = with lib.maintainers; [ jchw ];
    };
  }
)
