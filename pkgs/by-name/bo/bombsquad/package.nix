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
  version = "1.8.10";

  src = fetchurl {
    url = archiveUrl archive.name finalAttrs.version;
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
