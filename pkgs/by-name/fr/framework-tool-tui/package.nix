{
  lib,
  rustPlatform,
  fetchFromGitHub,
  pkg-config,
  udev,
  libgit2,
}:
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "framework-tool-tui";
  version = "0.10.1";

  src = fetchFromGitHub {
    owner = "grouzen";
    repo = "framework-tool-tui";
    tag = "v${finalAttrs.version}";
    hash = "sha256-o2NbE+BverBbAiAfXP05Q9c53GEevxeGenX0vBuBZjM=";
  };

  cargoHash = "sha256-PFWNQWLZ9zyRb0rgRpafBGi6hxgPJDitvmxE3Co0JMU=";

  nativeBuildInputs = [ pkg-config ];
  buildInputs = [
    libgit2
    udev
  ];

  meta = {
    description = "TUI for controlling and monitoring Framework Computers hardware";
    longDescription = ''
      A snappy TUI dashboard for controlling and monitoring your Framework Laptop hardware —
      charging, privacy, lighting, USB PD ports, and more.
    '';
    homepage = "https://github.com/grouzen/framework-tool-tui";
    changelog = "https://github.com/grouzen/framework-tool-tui/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.mit;
    platforms = [ "x86_64-linux" ];
    maintainers = with lib.maintainers; [
      griffi-gh
      autra
    ];
    mainProgram = "framework-tool-tui";
  };
})
