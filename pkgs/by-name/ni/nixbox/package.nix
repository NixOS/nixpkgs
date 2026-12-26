{
  lib,
  stdenv,
  rustPlatform,
  fetchFromGitHub,
  makeWrapper,
  pkg-config,
  desktop-file-utils,
  aws-lc,
  fontconfig,
  freetype,
  libx11,
  libxcb,
  libxkbcommon,
  mesa,
  vulkan-loader,
  wayland,
  gh,
  git,
  jujutsu,
  nix,
}:

let
  graphicsLibraries = [
    libx11
    libxcb
    libxkbcommon
    vulkan-loader
    wayland
  ];
in
rustPlatform.buildRustPackage (finalAttrs: {
  __structuredAttrs = true;

  pname = "nixbox";
  version = "0.5.5";

  src = fetchFromGitHub {
    owner = "SINGH-RAJVEER";
    repo = "nixbox";
    tag = "v${finalAttrs.version}";
    hash = "sha256-Qu49MUl0W0Xx5J0qndqo+cQQzlE99H7NsNyZRaMmVC0=";
  };

  cargoHash = "sha256-0otLI6lWXZv0sP1LAWvP7h7vu8xBi0ADPBdQ2I6jJiM=";

  cargoBuildFlags = [
    "-p"
    "nixbox"
  ];
  cargoTestFlags = finalAttrs.cargoBuildFlags;
  buildFeatures = [ "native" ];
  checkFeatures = finalAttrs.buildFeatures;

  strictDeps = true;
  nativeBuildInputs = [
    desktop-file-utils
    makeWrapper
    pkg-config
  ];
  buildInputs = [
    aws-lc
    fontconfig
    freetype
  ]
  ++ graphicsLibraries;
  nativeCheckInputs = [
    git
    jujutsu
  ];

  env.NIXBOX_LAVAPIPE_ICD = "${mesa}/share/vulkan/icd.d/lvp_icd.${stdenv.hostPlatform.parsed.cpu.name}.json";

  postInstall = ''
    test -r "$NIXBOX_LAVAPIPE_ICD"
    install -Dm644 assets/nixbox.svg "$out/share/icons/hicolor/scalable/apps/nixbox.svg"
    install -Dm644 assets/nixbox.desktop.in "$out/share/applications/nixbox.desktop"
    substituteInPlace "$out/share/applications/nixbox.desktop" \
      --replace-fail '@NIXBOX_EXEC@' "$out/bin/nixbox-gui"
    desktop-file-validate "$out/share/applications/nixbox.desktop"
  '';

  postFixup = ''
    wrapProgram "$out/bin/nixbox-gui" \
      --suffix PATH : ${
        lib.makeBinPath [
          gh
          git
          jujutsu
          nix
        ]
      } \
      --prefix LD_LIBRARY_PATH : ${lib.makeLibraryPath graphicsLibraries}
  '';

  meta = {
    description = "Desktop package manager for NixOS and Home Manager";
    homepage = "https://github.com/SINGH-RAJVEER/nixbox";
    changelog = "https://github.com/SINGH-RAJVEER/nixbox/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.gpl3Plus;
    maintainers = with lib.maintainers; [ rajveer ];
    mainProgram = "nixbox-gui";
    platforms = [
      "x86_64-linux"
      "aarch64-linux"
    ];
  };
})
