{
  lib,
  stdenv,
  ogre,
  cegui,
  fetchFromGitHub,

  # nativeBuildInputs
  cmake,
  desktopToDarwinBundle,
  makeWrapper,
  pkg-config,

  # buildInputs
  boost183,
  ois,
  openal,
  sfml_2,

  # passthru
  unstableGitUpdater,
}:

let
  # same options as upstream's snapcraft.yaml
  ogre' = ogre.overrideAttrs (old: {
    cmakeFlags = old.cmakeFlags ++ [
      "-DOGRE_RESOURCEMANAGER_STRICT=0"
      (lib.cmakeBool "OGRE_NODELESS_POSITIONING" true)
    ];
  });
  cegui' = cegui.override {
    ogre = ogre';
  };
in
stdenv.mkDerivation {
  pname = "opendungeons";
  version = "0.7.1-unstable-2026-11-17";

  src = fetchFromGitHub {
    owner = "paroj";
    repo = "OpenDungeons";
    rev = "d9d0a6a1272ab2469f28d0ee9f4b557b2427cbc5";
    hash = "sha256-xVV8wnnTNj2+E8r7qrkE0HMAbSdvBNMIqSA4zGY7vwc=";
  };

  patches = [
    # fix crashes when starting another game without quitting
    # https://github.com/paroj/OpenDungeons/pull/1
    ./fix-minimap-crashes.patch
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [
    # https://github.com/paroj/OpenDungeons/pull/2
    ./support-macos.patch
  ];

  # the crash handler only supports x86, elsewhere it returns and the crash repeats forever
  postPatch =
    lib.optionalString (!stdenv.hostPlatform.isx86_64) ''
      cp source/utils/StackTrace{Stub,Unix}.cpp
    ''
    # desktopToDarwinBundle needs names instead of paths
    + lib.optionalString stdenv.hostPlatform.isDarwin ''
      substituteInPlace cmake/config/opendungeons.desktop.in \
        --replace-fail 'Exec=@OD_BIN_PATH@/opendungeons' 'Exec=opendungeons' \
        --replace-fail 'Icon=@OD_ICON_FULLPATH@' 'Icon=opendungeons'
    '';

  strictDeps = true;

  nativeBuildInputs = [
    cmake
    pkg-config
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [
    desktopToDarwinBundle
    makeWrapper
  ];

  buildInputs = [
    boost183
    cegui'
    ogre'
    ois
    openal
    sfml_2
  ];

  cmakeFlags = [
    (lib.cmakeFeature "OD_BIN_PATH" "${placeholder "out"}/bin")
    (lib.cmakeFeature "OD_PLUGINS_CFG_PATH" "${placeholder "out"}/etc/opendungeons")
    (lib.cmakeBool "OD_TREAT_WARNINGS_AS_ERRORS" false)
  ];

  # run the game from inside the app bundle, so that the command has a Dock icon too
  postFixup = lib.optionalString stdenv.hostPlatform.isDarwin ''
    app=$out/Applications/OpenDungeons.app/Contents/MacOS/OpenDungeons
    mv -f $out/bin/opendungeons $app
    makeWrapper $app $out/bin/opendungeons
  '';

  passthru = {
    updateScript = unstableGitUpdater { };
  };

  meta = {
    description = "Open source, real time strategy game sharing game elements with the Dungeon Keeper series and Evil Genius";
    mainProgram = "opendungeons";
    homepage = "https://opendungeons.github.io";
    license = with lib.licenses; [
      gpl3Plus
      zlib
      mit
      cc-by-sa-30
      cc0
      ofl
      cc-by-30
    ];
    maintainers = with lib.maintainers; [ iedame ];
    platforms = lib.platforms.linux ++ lib.platforms.darwin;
  };
}
