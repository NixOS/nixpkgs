{
  lib,
  rustPlatform,
  fetchFromGitHub,
  autoPatchelfHook,
  aws-lc,
  cargo-tauri,
  pkg-config,
  wrapGAppsHook3,
  glib-networking,
  gtk3,
  libayatana-appindicator,
  librsvg,
  libsoup_3,
  openssl,
  webkitgtk_4_1,
  xdotool,
  nix-update-script,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "shiori-linux";
  version = "3.1.0-unstable-2026-12-08";

  src = fetchFromGitHub {
    owner = "Pufikas";
    repo = "shiori_linux";
    rev = "afdd1ec1a651a51489475aeb37a1e6e76d94a144";
    hash = "sha256-aXl26ZyLseO1JKIaN7y2m8toyIy9WnLTDs0kdWYIFOs=";
  };

  patches = [ ./normalize-game-path-separators.patch ];

  cargoRoot = "src-tauri";
  buildAndTestSubdir = finalAttrs.cargoRoot;

  cargoHash = "sha256-SLf/Tj5EqQUSVStcclhfbVkn0QOOkswmJxyULLRnV8M=";

  nativeBuildInputs = [
    autoPatchelfHook
    cargo-tauri.hook
    pkg-config
    wrapGAppsHook3
  ];

  buildInputs = [
    aws-lc
    glib-networking
    gtk3
    libayatana-appindicator
    librsvg
    libsoup_3
    openssl
    webkitgtk_4_1
    xdotool
  ];

  runtimeDependencies = [ libayatana-appindicator ];

  __structuredAttrs = true;
  preFixup = ''
    gappsWrapperArgs+=(
      --prefix PATH : ${lib.makeBinPath [ xdotool ]}
    )
  '';

  passthru.updateScript = nix-update-script {
    extraArgs = [ "--version=branch" ];
  };

  meta = {
    description = "Discord rich presence and reading tracker for visual novels (Linux port)";
    homepage = "https://github.com/Pufikas/shiori_linux";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ oto ];
    platforms = lib.platforms.linux;
    mainProgram = "shiori";
  };
})
