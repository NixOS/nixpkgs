{
  lib,
  rustPlatform,
  fetchFromGitHub,
  pkg-config,
  stdenv,
  python3,
  libxcb-wm,
  libxkbcommon,
  vulkan-loader,
  libGL,
  libx11,
  libxcb,
  libxcursor,
  wayland,
  versionCheckHook,
  nix-update-script,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "octa-sine";
  version = "0.9.1";
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "greatest-ape";
    repo = "OctaSine";
    tag = "v${finalAttrs.version}";
    hash = "sha256-Vr1L5B7dF0pJieE/Zww/T6XbZadWMK5Fdq66qRfQFF0=";
  };

  cargoHash = "sha256-I+iZxngM8o4BIzjpowjf8l2m6MSY/NSSOd4TcYFjrIc=";

  nativeBuildInputs = [
    pkg-config
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [
    python3
  ];

  buildInputs = [
    libxcb-wm
    libxkbcommon
    vulkan-loader
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [
    libGL
    libx11
    libxcb
    libxcursor
    wayland
  ];

  doInstallCheck = true;
  nativeInstallCheckInputs = [ versionCheckHook ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Frequency modulation synthesizer plugin (VST2, CLAP). Runs on macOS, Windows and Linux";
    homepage = "https://github.com/greatest-ape/OctaSine";
    changelog = "https://github.com/greatest-ape/OctaSine/blob/${finalAttrs.src.tag}/CHANGELOG.md";
    license = lib.licenses.agpl3Only;
    maintainers = with lib.maintainers; [ drupol ];
    mainProgram = "octasine-cli";
    # `octasine-cli/src/plot.rs` (enabled by the default `plot` feature)
    # unconditionally references x86_64-only SIMD types (`Sse2PackedDouble`,
    # `AvxPackedDouble`), causing builds to fail on non-x86_64 platforms.
    platforms = [ "x86_64-linux" ];
  };
})
