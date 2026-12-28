{
  lib,
  rustPlatform,
  fetchFromGitea,
  pkg-config,
  libxkbcommon,
  pipewire,
  vulkan-loader,
  stdenv,
  alsa-lib,
  wayland,
  nix-update-script,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "midi-mixer-rs";
  version = "0.2.0";
  __structuredAttrs = true;

  src = fetchFromGitea {
    domain = "codeberg.org";
    owner = "rootile";
    repo = "midi-mixer-rs";
    tag = "v${finalAttrs.version}";
    hash = "sha256-uYxSSG99wjTBr/HSvHuxxyMNhYP1WbDfZlO6aNO81DU=";
  };

  cargoHash = "sha256-MCzyzzr5ioMAtSev3IBcYNbqNv+NSjTKZI4aC5fpbOE=";

  nativeBuildInputs = [
    pkg-config
    rustPlatform.bindgenHook
  ];

  buildInputs = [
    libxkbcommon
    pipewire
    vulkan-loader
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [
    alsa-lib
    wayland
  ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Use a MIDI device to change the volume of your applications";
    homepage = "https://codeberg.org/rootile/midi-mixer-rs";
    license = lib.licenses.bsd3;
    maintainers = with lib.maintainers; [ rootile ];
    mainProgram = "midi-mixer-rs";
  };
})
