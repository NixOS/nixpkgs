{
  lib,
  stdenv,
  fetchurl,
  python314,
  sdl3,
  libglvnd,
  zstd,
  cairo,
  pango,
  libvorbis,
  openal,
  curl,
  gnugrep,
  gnused,
  libgcc,
  makeBinaryWrapper,
  makeDesktopItem,
  autoPatchelfHook,
  copyDesktopItems,
  writeShellApplication,
  commandLineArgs ? "",
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
<<<<<<< HEAD
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  genericUpdater,
}:
let
  archive =
    {
      x86_64-linux = {
        name = "BombSquad_Linux_x86_64";
        hash = "sha256-7Y29LfPD5xbnmtCscfo7i03QgAnSPGI9WSR1pwBb8kg=";
      };
      aarch64-linux = {
        name = "BombSquad_Linux_Arm64";
        hash = "sha256-wToTflonUCtZrP5/zYB/6axTBzTkx1W2ZsW9dRtIJ94=";
      };
    }
    .${stdenv.targetPlatform.system} or (throw "${stdenv.targetPlatform.system} is unsupported.");
<<<<<<< HEAD
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
  common-updater-scripts,
}:
let
  archives = {
    x86_64-linux = {
      name = "BombSquad_Linux_x86_64";
      hash = "sha256-djIwSkib3jU+w3yO4vRkQ+J0gcjEnRmDc9Z0B8aPFkU=";
    };
    aarch64-linux = {
      name = "BombSquad_Linux_Arm64";
      hash = "sha256-pFQBDQVxGvrS7WbANxtvNkzfU2rf6PPymIo5EiwS3RM=";
    };
  };

  archive =
    archives.${stdenv.targetPlatform.system}
      or (throw "${stdenv.targetPlatform.system} is unsupported.");

  archiveUrl =
    name: version: "https://files.ballistica.net/bombsquad/builds/old/${name}_${version}.tar.gz";
<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
  genericUpdater,
}:
let
  archive =
    {
      x86_64-linux = {
        name = "BombSquad_Linux_x86_64";
        hash = "sha256-7Y29LfPD5xbnmtCscfo7i03QgAnSPGI9WSR1pwBb8kg=";
      };
      aarch64-linux = {
        name = "BombSquad_Linux_Arm64";
        hash = "sha256-wToTflonUCtZrP5/zYB/6axTBzTkx1W2ZsW9dRtIJ94=";
      };
    }
    .${stdenv.targetPlatform.system} or (throw "${stdenv.targetPlatform.system} is unsupported.");
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  bombsquadIcon = fetchurl {
    url = "https://files.ballistica.net/bombsquad/promo/BombSquadIcon.png";
    hash = "sha256-MfOvjVmjhLejrJmdLo/goAM9DTGubnYGhlN6uF2GugA=";
  };

in
stdenv.mkDerivation (finalAttrs: {
  pname = "bombsquad";
  # Note: This version trails behind the latest version by one since the latest
  # version sometimes gets replaced for minor updates. The builds in /old/ are
  # stable.
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
<<<<<<< HEAD
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  version = "1.8.6";

  src = fetchurl {
    url = "https://files.ballistica.net/bombsquad/builds/old/${archive.name}_${finalAttrs.version}.tar.gz";
<<<<<<< HEAD
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
  version = "1.8.10";

  src = fetchurl {
    url = archiveUrl archive.name finalAttrs.version;
<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
  version = "1.8.6";

  src = fetchurl {
    url = "https://files.ballistica.net/bombsquad/builds/old/${archive.name}_${finalAttrs.version}.tar.gz";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    inherit (archive) hash;
  };

  sourceRoot = "${archive.name}_${finalAttrs.version}";

  buildInputs = [
    sdl3
    cairo
    libgcc
    libglvnd
    libvorbis
    openal
    pango
    python314
    zstd
  ];

  nativeBuildInputs = [
    autoPatchelfHook
    copyDesktopItems
    makeBinaryWrapper
  ];

  desktopItems = [
    (makeDesktopItem {
      name = "bombsquad";
      genericName = "bombsquad";
      desktopName = "BombSquad";

      icon = "bombsquad";
      exec = "bombsquad";
      comment = "An explosive arcade-style party game.";
      categories = [ "Game" ];
    })
  ];

  installPhase = ''
    runHook preInstall

    mkdir -p $out/bin $out/libexec $out/share/bombsquad/ba_data

    install -Dm555 -t $out/libexec ${finalAttrs.meta.mainProgram}
    # x86_64 bundles Discord partner SDK; aarch64 currently does not.
    if [ -e libdiscord_partner_sdk.so ]; then
      install -Dm555 -t $out/libexec libdiscord_partner_sdk.so
    fi
    cp -r ba_data $out/share/bombsquad

    makeWrapper "$out/libexec/${finalAttrs.meta.mainProgram}" "$out/bin/${finalAttrs.meta.mainProgram}" \
      --add-flags ${lib.escapeShellArg commandLineArgs} \
      --add-flags "-d $out/share/bombsquad"

    install -Dm444 ${bombsquadIcon} $out/share/icons/bombsquad.png

    runHook postInstall
  '';

<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
<<<<<<< HEAD
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  passthru.updateScript = genericUpdater {
    versionLister = lib.getExe (writeShellApplication {
      name = "bombsquad-versionLister";
      runtimeInputs = [
        curl
        gnugrep
        gnused
      ];
      text = ''
        curl -sL "https://files.ballistica.net/bombsquad/builds/CHANGELOG.md" \
            | grep -oP '^### \K\d+\.\d+\.\d+' \
            | sed -n 2p
      '';
    });
  };
<<<<<<< HEAD
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
  # Each platform has its own tarball, so prefetch every one of them instead of
  # letting update-source-version build the (foreign-platform) fetcher.
  passthru.updateScript = lib.getExe (writeShellApplication {
    name = "bombsquad-update";
    runtimeInputs = [
      curl
      gnugrep
      gnused
      common-updater-scripts
    ];
    text = ''
      version=$(
        curl -sL "https://files.ballistica.net/bombsquad/builds/CHANGELOG.md" \
          | grep -oP '^### \K\d+\.\d+\.\d+' \
          | sed -n 2p
      )

      if [[ "$version" == "${finalAttrs.version}" ]]; then
        echo "bombsquad is already up to date at $version"
        exit 0
      fi

      ${lib.concatMapAttrsStringSep "\n" (system: { name, ... }: ''
        hash=$(nix-prefetch-url --type sha256 "${archiveUrl name "$version"}")
        hash=$(nix --extra-experimental-features nix-command hash convert --hash-algo sha256 --to sri "$hash")
        update-source-version bombsquad "$version" "$hash" --system=${system} --ignore-same-version
      '') archives}
    '';
  });
<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
  passthru.updateScript = genericUpdater {
    versionLister = lib.getExe (writeShellApplication {
      name = "bombsquad-versionLister";
      runtimeInputs = [
        curl
        gnugrep
        gnused
      ];
      text = ''
        curl -sL "https://files.ballistica.net/bombsquad/builds/CHANGELOG.md" \
            | grep -oP '^### \K\d+\.\d+\.\d+' \
            | sed -n 2p
      '';
    });
  };
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  meta = {
    description = "Free, multiplayer, arcade-style game for up to eight players that combines elements of fighting games and first-person shooters (FPS)";
    homepage = "https://ballistica.net";
    changelog = "https://ballistica.net/downloads?display=changelog";
    license = with lib.licenses; [
      mit
      unfree
    ];
    maintainers = with lib.maintainers; [
      syedahkam
      mrmaxmeier
    ];
    mainProgram = "bombsquad";
    platforms = lib.platforms.linux;
  };
})
