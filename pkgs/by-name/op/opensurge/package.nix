{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  ninja,
  allegro5,
  libglvnd,
  surgescript,
  physfs,
  libicns,
  libx11,
  makeWrapper,
  versionCheckHook,
  nix-update-script,
  writeText,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "opensurge";
  version = "0.6.1.3";

  src = fetchFromGitHub {
    owner = "alemart";
    repo = "opensurge";
    tag = "v${finalAttrs.version}";
    hash = "sha256-gTJaP2sW8dTOxcd+gjYEDW01SEBSXv9gEg0+1xCqmlk=";
  };

  # Don't replace the Dock icon with the tiny window icon
  postPatch = lib.optionalString stdenv.hostPlatform.isDarwin ''
    substituteInPlace src/core/video.c \
      --replace-fail '    set_display_icon(display);' ""
  '';

  nativeBuildInputs = [
    cmake
    ninja
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [
    libicns
    makeWrapper
  ];

  buildInputs = [
    allegro5
    libglvnd
    physfs
    surgescript
    libx11
  ];

  cmakeFlags = [
    "-DGAME_BINDIR=${placeholder "out"}/${
      if stdenv.hostPlatform.isDarwin then "Applications/OpenSurge.app/Contents/MacOS" else "bin"
    }"
    "-DDESKTOP_ICON_PATH=${placeholder "out"}/share/pixmaps"
    "-DDESKTOP_METAINFO_PATH=${placeholder "out"}/share/metainfo"
    "-DDESKTOP_ENTRY_PATH=${placeholder "out"}/share/applications"
    "-DWANT_BUILD_DATE=OFF"
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [
    # On macOS, the game only looks for its data in the app bundle
    "-DGAME_DATADIR=${placeholder "out"}/Applications/OpenSurge.app/Contents/Resources"
  ];

  postInstall =
    let
      infoPlist = writeText "Info.plist" (
        lib.generators.toPlist { escape = true; } {
          CFBundleExecutable = "opensurge";
          CFBundleIconFile = "opensurge.icns";
          CFBundleIdentifier = "org.opensurge2d.OpenSurge";
          CFBundleName = "Open Surge";
          CFBundlePackageType = "APPL";
          CFBundleShortVersionString = finalAttrs.version;
          CFBundleVersion = finalAttrs.version;
        }
      );
    in
    lib.optionalString stdenv.hostPlatform.isDarwin ''
      app=$out/Applications/OpenSurge.app
      install -Dm644 ${infoPlist} $app/Contents/Info.plist
      png2icns $app/Contents/Resources/opensurge.icns ../src/misc/icon{128,256}.png
      makeWrapper $app/Contents/MacOS/opensurge $out/bin/opensurge
    '';

  nativeInstallCheckInputs = [ versionCheckHook ];
  # Darwin fails with "Critical error: required built-in appearance SystemAppearance not found"
  doInstallCheck = !stdenv.hostPlatform.isDarwin;

  passthru.updateScript = nix-update-script { };

  meta = {
    mainProgram = "opensurge";
    description = "Fun 2D retro platformer inspired by Sonic games and a game creation system";
    homepage = "https://opensurge2d.org/";
    downloadPage = "https://github.com/alemart/opensurge";
    changelog = "https://github.com/alemart/opensurge/blob/v${finalAttrs.version}/CHANGES.md";
    license = lib.licenses.gpl3Only;
    platforms = lib.platforms.all;
    maintainers = with lib.maintainers; [ iedame ];
  };
})
