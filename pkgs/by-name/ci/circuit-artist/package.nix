{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  pkg-config,
  rapidjson,
  buildPackages,
  makeShellWrapper,
  makeDesktopItem,
  copyDesktopItems,
  unstableGitUpdater,
}:
stdenv.mkDerivation (finalAttrs: {
  pname = "circuit-artist";
  version = "1.0.5-unstable-2026-12-16";

  src = fetchFromGitHub {
    owner = "lets-all-be-stupid-forever";
    repo = "circuit-artist";
    fetchSubmodules = true;
    rev = "e804e7f1d8b2f27031a2c1aad7b35104af17e304";
    hash = "sha256-WY8gY3IqXqcUqEyxYKqJ2hpVmXpe88eWlM4nxwFHmV4=";
  };

  __structuredAttrs = true;
  strictDeps = true;

  nativeBuildInputs = [
    cmake
    pkg-config
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [
    # override doesn't preserve splicing https://github.com/NixOS/nixpkgs/issues/132651
    # Has to use `makeShellWrapper` from `buildPackages` even though `makeShellWrapper` from the inputs is spliced because `propagatedBuildInputs` would pick the wrong one because of a different offset.
    (buildPackages.wrapGAppsHook3.override { makeWrapper = buildPackages.makeShellWrapper; })
    copyDesktopItems
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [ makeShellWrapper ];

  buildInputs = [ rapidjson ];

  cmakeFlags = lib.optionals stdenv.hostPlatform.isDarwin [
    (lib.cmakeBool "MACOS_BUNDLE" true)
  ];

  installPhase = ''
    runHook preInstall

    cd ..

    install -Dm755 -T "./build/ca_cli" "$out/bin/circuit-artist-cli"
  ''
  + lib.optionalString stdenv.hostPlatform.isLinux ''
    install -Dm755 -T "./build/ca" "$out/bin/circuit-artist"

    install -Dm444 -T "./assets/imgs/icon2.png" "$out/share/icons/hicolor/16x16/apps/circuit-artist.png"
    install -Dm444 -T "./assets/imgs/icon32.png" "$out/share/icons/hicolor/32x32/apps/circuit-artist.png"
  ''
  + lib.optionalString stdenv.hostPlatform.isDarwin ''
    mkdir -p "$out/Applications"
    mv "./build/ca.app" "$out/Applications/Circuit Artist.app"
  ''
  + ''
    mkdir -p "$out/share/circuit-artist"
    mv "./assets" "$out/share/circuit-artist"

    runHook postInstall
  '';

  # The CLI keeps its own data dir default (a temp dir), so wrap each binary
  dontWrapGApps = true;

  postFixup = ''
    caWrapperArgs=(
      --run "export CA_ASSET_DIR=\''${CA_ASSET_DIR:-"$out/share/circuit-artist/assets"}"
      --run 'export CA_DATA_DIR=''${CA_DATA_DIR:-''${XDG_DATA_HOME:-~/.local/share}/circuit-artist}'
    )
    wrapProgram "$out/bin/circuit-artist-cli" \
      --set-default CA_ASSET_DIR "$out/share/circuit-artist/assets"
  ''
  + lib.optionalString stdenv.hostPlatform.isLinux ''
    wrapProgram "$out/bin/circuit-artist" "''${gappsWrapperArgs[@]}" "''${caWrapperArgs[@]}"
  ''
  + lib.optionalString stdenv.hostPlatform.isDarwin ''
    wrapProgram "$out/Applications/Circuit Artist.app/Contents/MacOS/ca" "''${caWrapperArgs[@]}"
    ln -s "$out/Applications/Circuit Artist.app/Contents/MacOS/ca" "$out/bin/circuit-artist"
  '';

  desktopItems = [
    (makeDesktopItem {
      name = "circuit-artist";
      icon = "circuit-artist";
      exec = "circuit-artist";
      desktopName = "Circuit Artist";
      genericName = "Circuit Simulator";
      comment = finalAttrs.meta.description;
      categories = [ "Game" ];
    })
  ];

  passthru.updateScript = unstableGitUpdater { tagPrefix = "v"; };

  meta = {
    mainProgram = "circuit-artist";
    description = "Digital circuit drawing and simulation game";
    homepage = "https://github.com/lets-all-be-stupid-forever/circuit-artist";
    license = lib.licenses.gpl3Only;
    platforms = lib.platforms.linux ++ lib.platforms.darwin;
    maintainers = with lib.maintainers; [
      _0xAdk
      iedame
    ];
  };
})
