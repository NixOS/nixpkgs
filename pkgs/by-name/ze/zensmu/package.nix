{
  lib,
  rustPlatform,
  fetchFromGitHub,
  pkg-config,
  libxkbcommon,
  makeBinaryWrapper,
  libGL,
  libx11,
  libxcb,
  libxcursor,
  libxi,
  libxrandr,
  wayland,
  nix-update-script,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "zensmu";
  version = "0.7.4";
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "brauliobo";
    repo = "zensmu";
    tag = "v${finalAttrs.version}";
    hash = "sha256-JcY7RZ51wFJyGgAXerwWJqMOVbI1yBxk4oBE+R45SWE=";
  };

  cargoHash = "sha256-pYBHHag8xcASyjhqe6E4EQx/Uyr5FHuPt+zJU5z1gmM=";

  nativeBuildInputs = [
    pkg-config
    makeBinaryWrapper
  ];

  buildInputs = [
    libxkbcommon
    wayland
  ];

  postInstall = ''
    wrapProgram $out/bin/zensmu-gui \
          --prefix LD_LIBRARY_PATH : "${
            lib.makeLibraryPath [
              libGL
              libx11
              libxcb
              libxcursor
              libxi
              libxkbcommon
              libxrandr
              wayland
            ]
          }"
  '';

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Safety-first Rust CLI, live TUI, and unprivileged GUI for AMD Ryzen SMU control and telemetry on Linux";
    homepage = "https://github.com/brauliobo/zensmu";
    changelog = "https://github.com/brauliobo/zensmu/blob/${finalAttrs.src.rev}/CHANGELOG.md";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ frai3mega ];
    mainProgram = "zensmu";
    platforms = lib.platforms.linux;
  };
})
