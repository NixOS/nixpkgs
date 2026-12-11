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
  version = "0.9.0";

  src = fetchFromGitHub {
    owner = "grouzen";
    repo = "framework-tool-tui";
    tag = "v${finalAttrs.version}";
    hash = "sha256-L3rxEt38bKaXOWsWCSTEtgDahaWY3Y/ZO+r7uQ/Nrhg=";
  };

  cargoHash = "sha256-sTSZk4wlq8Fo5UBMB1+q3ObytrM/06qZK/6PPy5OO8A=";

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
