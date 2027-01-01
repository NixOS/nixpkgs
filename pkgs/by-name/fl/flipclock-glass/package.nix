{
  lib,
  stdenv,
  fetchFromGitHub,
  meson,
  ninja,
  pkg-config,
  wayland-scanner,
  wrapGAppsHook3,
  cairo,
  freetype,
  gtk3,
  gtk-layer-shell,
  SDL2,
  SDL2_ttf,
  wayland,
  wayland-protocols,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "flipclock-glass";
  version = "1.0.1";

  src = fetchFromGitHub {
    owner = "leonewt0n";
    repo = "flipclock";
    tag = "v${finalAttrs.version}";
    hash = "sha256-43ovm+n7IonYIBzoOZUIe+TmqFiyGN0PgSLEFu+b1AI=";
  };

  __structuredAttrs = true;
  strictDeps = true;

  nativeBuildInputs = [
    meson
    ninja
    pkg-config
    wayland-scanner
    wrapGAppsHook3
  ];

  buildInputs = [
    cairo
    freetype
    gtk3
    gtk-layer-shell
    SDL2
    SDL2_ttf
    wayland
    wayland-protocols
  ];

  postInstall = ''
    install -Dm644 ../dists/flipclock.kdl -t "$out/share/doc/flipclock-glass"
    install -Dm644 ../dists/COPYING -t "$out/share/licenses/flipclock"
  '';

  doInstallCheck = true;
  installCheckPhase = ''
    runHook preInstallCheck
    SDL_VIDEODRIVER=dummy "$out/bin/flipclock" -v | grep -Fx "${finalAttrs.version}"
    test -s "$out/share/fonts/flipclock.ttf"
    runHook postInstallCheck
  '';

  meta = {
    description = "Flip clock with translucent cards and a Wayland layer-shell overlay";
    homepage = "https://github.com/leonewt0n/flipclock";
    license = with lib.licenses; [
      asl20
      gpl3Plus
    ];
    maintainers = [ lib.maintainers.leonewt0n ];
    mainProgram = "flipclock";
    platforms = lib.platforms.linux;
  };
})
