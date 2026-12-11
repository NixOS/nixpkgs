{
  lib,
  stdenv,
  stdenvNoCC,
  runCommand,
  fetchurl,
  appimageTools,
  makeWrapper,
  asar,
  unzip,
  writeShellApplication,
  curl,
  common-updater-scripts,
}:
let
  pname = "beeper";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "4.3.352";
=======
<<<<<<< HEAD
  version = "4.3.352";
=======
  version = "4.3.418";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "4.3.418";
=======
  version = "4.3.352";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  inherit (stdenv.hostPlatform) system;

  sources = {
    x86_64-linux = fetchurl {
      url = "https://beeper-desktop.download.beeper.com/builds/Beeper-${version}-x86_64.AppImage";
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
<<<<<<< HEAD
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
      hash = "sha256-tkL4PXCNTknEpdHnSdhsXlzO141tC31ak3yX66dV4Eg=";
    };
    aarch64-linux = fetchurl {
      url = "https://beeper-desktop.download.beeper.com/builds/Beeper-${version}-arm64.AppImage";
      hash = "sha256-O6ZTCfkL1dTvv0E1v1rtQT+6jLpK6Lerr77v+DB4gno=";
<<<<<<< HEAD
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
      hash = "sha256-OCjaU7srw9n8MkPP5+Jmzg45DewrYYPlT2jE5cbJEjY=";
    };
    aarch64-linux = fetchurl {
      url = "https://beeper-desktop.download.beeper.com/builds/Beeper-${version}-arm64.AppImage";
      hash = "sha256-RDHLKhe9XzObmejadI00qrcRSu1qrZt7qtiDo5MakHw=";
<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
      hash = "sha256-tkL4PXCNTknEpdHnSdhsXlzO141tC31ak3yX66dV4Eg=";
    };
    aarch64-linux = fetchurl {
      url = "https://beeper-desktop.download.beeper.com/builds/Beeper-${version}-arm64.AppImage";
      hash = "sha256-O6ZTCfkL1dTvv0E1v1rtQT+6jLpK6Lerr77v+DB4gno=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    };
    aarch64-darwin = fetchurl {
      # Zip unpacks cleanly with unzip; the download API redirects to a .dmg.
      url = "https://beeper-desktop.download.beeper.com/builds/Beeper-${version}-arm64-mac.zip";
<<<<<<< HEAD
<<<<<<< HEAD
      hash = "sha256-+ojDim7K9AsyCzcogOvtLLr9mn/5e+We+pW7Po5AJSQ=";
=======
<<<<<<< HEAD
      hash = "sha256-+ojDim7K9AsyCzcogOvtLLr9mn/5e+We+pW7Po5AJSQ=";
=======
      hash = "sha256-gXcSELrslw8iNbqg62VX6/BgdwJ3MbojDOn5JayFcuA=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
      hash = "sha256-gXcSELrslw8iNbqg62VX6/BgdwJ3MbojDOn5JayFcuA=";
=======
      hash = "sha256-+ojDim7K9AsyCzcogOvtLLr9mn/5e+We+pW7Po5AJSQ=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    };
  };

  src = sources.${system} or (throw "beeper is not supported on ${system}");

  # Beeper 4.2.985+ ships AppImages without the type-2 magic bytes
  # (ASCII "AI" + 0x02 at ELF offset 8) that appimageTools.extract requires.
  linuxSrc = runCommand "Beeper-${version}-appimage" { inherit src; } ''
    cp $src $out
    chmod +w $out
    printf 'AI\x02' | dd of=$out bs=1 seek=8 conv=notrunc status=none
  '';

  meta = {
    description = "Universal chat app";
    longDescription = ''
      Beeper is a universal chat app. With Beeper, you can send
      and receive messages to friends, family and colleagues on
      many different chat networks.
    '';
    homepage = "https://beeper.com";
    license = lib.licenses.unfree;
    maintainers = with lib.maintainers; [
      jshcmpbll
      zh4ngx
      aspauldingcode
    ];
    platforms = lib.attrNames sources;
    sourceProvenance = with lib.sourceTypes; [ binaryNativeCode ];
    mainProgram = "beeper";
  };

  passthru = {
    inherit sources;
    updateScript = lib.getExe (writeShellApplication {
      name = "update-beeper";
      runtimeInputs = [
        curl
        common-updater-scripts
      ];
      text = ''
        set -o errexit
        latestLinux="$(curl --silent --output /dev/null --write-out "%{redirect_url}\n" https://api.beeper.com/desktop/download/linux/x64/stable/com.automattic.beeper.desktop)"
        version="$(echo "$latestLinux" | grep --only-matching --extended-regexp '[0-9]+\.[0-9]+\.[0-9]+')"
        for platform in ${lib.escapeShellArgs (lib.attrNames sources)}; do
          update-source-version beeper "$version" --ignore-same-version --source-key="passthru.sources.$platform"
        done
      '';
    });
  };

  linux =
    let
      appimageContents = appimageTools.extract {
        inherit pname version;
        src = linuxSrc;

        postExtract = ''
          appRoot="$out/resources/app"
          ${lib.getExe asar} extract "$out/resources/app.asar" "$appRoot"
          rm "$out/resources/app.asar"

          # disable creating a desktop file and icon in the home folder during runtime
          linuxConfigFilename=$appRoot/build/main/linux-*.mjs
          echo "export function registerLinuxConfig() {}" > $linuxConfigFilename

          # Disable (no-op) updater setup and checks without removing the methods
<<<<<<< HEAD
<<<<<<< HEAD
          updateEntryFilename=$appRoot/build/main/main-entry-*.mjs
=======
<<<<<<< HEAD
          updateEntryFilename=$appRoot/build/main/main-entry-*.mjs
=======
          updateEntryFilename=$appRoot/build/main/AutoUpdater-*.mjs
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
          updateEntryFilename=$appRoot/build/main/AutoUpdater-*.mjs
=======
          updateEntryFilename=$appRoot/build/main/main-entry-*.mjs
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
          for method in 'async checkForUpdates' 'async runCheck' scheduleNextAutomaticCheck; do
            signature="$method\([^)]*\)\{"
            [ "$(grep -oE "$signature" $updateEntryFilename | wc -l)" -eq 1 ] \
              || (echo "Expected one $method updater method" >&2; exit 1)
            sed -i -E "s/$signature/&return;/" $updateEntryFilename
          done

<<<<<<< HEAD
<<<<<<< HEAD
          signature='(register\([^)]*\)\{)([^{}]*\.on\("error",this\.onError\))'
=======
<<<<<<< HEAD
          signature='(register\([^)]*\)\{)([^{}]*\.on\("error",this\.onError\))'
=======
          signature='(register\([^)]*\)\{)([^{}]*\.on\(`error`,this\.onError\))'
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
          signature='(register\([^)]*\)\{)([^{}]*\.on\(`error`,this\.onError\))'
=======
          signature='(register\([^)]*\)\{)([^{}]*\.on\("error",this\.onError\))'
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
          [ "$(grep -oE "$signature" $updateEntryFilename | wc -l)" -eq 1 ] \
            || (echo "Expected one updater register method" >&2; exit 1)
          sed -i -E "s/$signature/\1return;\2/" $updateEntryFilename
        '';
      };
    in
    appimageTools.wrapAppImage {
      inherit
        pname
        version
        meta
        passthru
        ;

      src = appimageContents;

      extraPkgs = pkgs: [ pkgs.libsecret ];

      extraInstallCommands = ''
        install -Dm 644 ${appimageContents}/beepertexts.png $out/share/icons/hicolor/512x512/apps/beepertexts.png
        install -Dm 644 ${appimageContents}/beepertexts.desktop -t $out/share/applications/
        substituteInPlace $out/share/applications/beepertexts.desktop --replace-fail "AppRun" "beeper"

        . ${makeWrapper}/nix-support/setup-hook
        wrapProgram $out/bin/beeper \
          --add-flags "\''${NIXOS_OZONE_WL:+\''${WAYLAND_DISPLAY:+--ozone-platform-hint=auto --enable-features=WaylandWindowDecorations --enable-wayland-ime=true}}" \
          --set APPIMAGE beeper \
          --run 'exec >/dev/null' # as recommended in #486164
      '';
    };

  darwin = stdenvNoCC.mkDerivation {
    inherit
      pname
      version
      src
      meta
      passthru
      ;

    nativeBuildInputs = [
      unzip
      makeWrapper
    ];

    sourceRoot = ".";

    installPhase = ''
      runHook preInstall

      mkdir -p $out/{Applications,bin}
      cp -r "Beeper Desktop.app" $out/Applications/
      makeWrapper "$out/Applications/Beeper Desktop.app/Contents/MacOS/Beeper Desktop" $out/bin/beeper

      runHook postInstall
    '';
  };
in
if stdenv.hostPlatform.isDarwin then darwin else linux
