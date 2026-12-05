{
  lib,
  SDL2,
  copyDesktopItems,
  desktopToDarwinBundle,
  fetchFromGitHub,
  makeDesktopItem,
  pkg-config,
  stdenv,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "yapesdl";
  version = "0.81.1";

  src = fetchFromGitHub {
    owner = "calmopyrin";
    repo = "yapesdl";
    rev = "v${finalAttrs.version}";
    hash = "sha256-vCScQmkODKZKbvrauuR9WNTjjKEvlomfzB0QifHxSVs=";
  };

  # The Xcode resources directory yapeSDL clashes with the yapesdl binary on
  # case-insensitive file systems; the Makefile build doesn't use it
  postPatch = lib.optionalString stdenv.hostPlatform.isDarwin ''
    rm -r yapeSDL
  '';

  nativeBuildInputs = [
    SDL2
    copyDesktopItems
    pkg-config
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [
    desktopToDarwinBundle
  ];

  buildInputs = [
    SDL2
  ];

  makeFlags = [ "CC=${stdenv.cc.targetPrefix}c++" ];

  outputs = [
    "out"
    "doc"
  ];

  strictDeps = true;

  installPhase = ''
    runHook preInstall
    install -Dm755 yapesdl -t ''${!outputBin}/bin/
    install -Dm755 README.SDL -t ''${!outputDoc}/share/doc/yapesdl/

    icons=plus4.xcassets/MacAppIcon.appiconset
    for size in 16 32 128 512; do
      install -Dm644 $icons/icon_''${size}x''${size}.png \
        $out/share/icons/hicolor/''${size}x''${size}/apps/yapesdl.png
    done
    install -Dm644 $icons/icon_256.png $out/share/icons/hicolor/256x256/apps/yapesdl.png
    for size in 16 32 128 256 512; do
      install -Dm644 $icons/icon_''${size}x''${size}@2x.png \
        $out/share/icons/hicolor/''${size}x''${size}@2/apps/yapesdl.png
    done

    runHook postInstall
  '';

  desktopItems = [
    (makeDesktopItem {
      name = "yapesdl";
      exec = "yapesdl";
      icon = "yapesdl";
      desktopName = "YapeSDL";
      comment = "Commodore 64 and 264 family emulator";
      categories = [
        "Game"
        "Emulator"
      ];
    })
  ];

  meta = {
    homepage = "http://yape.plus4.net/";
    description = "Multiplatform Commodore 64 and 264 family emulator";
    changelog = "https://github.com/calmopyrin/yapesdl/releases/tag/${finalAttrs.src.rev}";
    license = lib.licenses.gpl2Plus;
    mainProgram = "yapesdl";
    maintainers = with lib.maintainers; [ iedame ];
    platforms = lib.platforms.unix;
  };
})
