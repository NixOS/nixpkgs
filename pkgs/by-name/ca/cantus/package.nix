{
  lib,
  fetchFromGitHub,
  rustPlatform,
  autoPatchelfHook,
  aws-lc,
  cacert,
  dav1d,
  libxkbcommon,
  makeBinaryWrapper,
  nix-update-script,
  pipewire,
  pkg-config,
  vulkan-loader,
  wayland,
  wireplumber,
  xdg-utils,
}:
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "cantus";
  version = "0.10.0";

  src = fetchFromGitHub {
    owner = "CodedNil";
    repo = "isthmus";
    tag = finalAttrs.version;
    hash = "sha256-kfSeD/N/ANBBuUpQkhYfT5kNMzNMBc9jLHvKGnzInag=";
  };

  cargoHash = "sha256-A03D6tmb0VvmP/f9m62UjEk2d6KkmE67C/1X9RYrLpk=";
  buildAndTestSubdir = "crates/cantus";

  nativeBuildInputs = [
    autoPatchelfHook
    makeBinaryWrapper
    pkg-config
  ];

  nativeCheckInputs = [ cacert ];

  buildInputs = [
    aws-lc
    dav1d
    libxkbcommon
    wayland
  ];

  runtimeDependencies = [ vulkan-loader ];

  postInstall = ''
    wrapProgram "$out/bin/cantus" --prefix PATH : "${
      lib.makeBinPath [
        pipewire
        wireplumber
        xdg-utils
      ]
    }"
  '';

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Interactive music widget for Wayland";
    homepage = "https://github.com/CodedNil/isthmus/tree/main/crates/cantus";
    license = with lib.licenses; [ gpl3Plus ];
    sourceProvenance = with lib.sourceTypes; [
      binaryBytecode
      fromSource
    ];
    mainProgram = "cantus";
    maintainers = with lib.maintainers; [ CodedNil ];
    platforms = lib.platforms.linux;
  };
})
