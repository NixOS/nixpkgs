{
  lib,
  rustPlatform,
  fetchFromGitHub,
  pkg-config,
  expat,
  fontconfig,
  freetype,
  libGL,
  libxkbcommon,
  wayland,
  libx11,
  libxcursor,
  libxi,
  libxrandr,
  libgcc,
  autoPatchelfHook,
  nix-update-script,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "md-viewer";
  version = "0.3.20";

  src = fetchFromGitHub {
    owner = "aydiler";
    repo = "md-viewer";
    rev = "v${finalAttrs.version}";
    hash = "sha256-U5Zo6/1U/doN2Iw4Am6PiOubLwV2Lld5F+1jgJ9oXvw=";
  };

  __structuredAttrs = true;

  cargoHash = "sha256-ii86WHjkfhf+E0c6vSSncGoQWxAKDhEobHvvGrUGYGY=";
  nativeBuildInputs = [
    pkg-config
    autoPatchelfHook
  ];

  buildInputs = [
    expat
    fontconfig
    freetype
    libGL
    libxkbcommon
    wayland
    libx11
    libxcursor
    libxi
    libxrandr
    libgcc
  ];

  # wayland-sys / x11-dl / glutin dlopen these at runtime, so they never
  # appear in DT_NEEDED and autoPatchelfHook needs an explicit hint.
  runtimeDependencies = finalAttrs.buildInputs;

  passthru.updateScript = nix-update-script { };

  meta = {
    changelog = "https://github.com/aydiler/md-viewer/releases/tag/v${finalAttrs.version}";
    description = "Fast, lightweight markdown viewer for Linux with tabs, file explorer, and live reload";
    homepage = "https://github.com/aydiler/md-viewer";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ m1m3-50 ];
    mainProgram = "md-viewer";
    platforms = lib.platforms.linux;
  };
})
