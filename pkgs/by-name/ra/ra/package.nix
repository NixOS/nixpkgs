{
  lib,
  rustPlatform,
  fetchFromGitHub,
  pkg-config,
  openssl,
  vulkan-loader,
  wayland,
  libxcb,
  libxkbcommon,
  bash,
  coreutils,
  gawk,
  gnugrep,
  gnused,
  makeWrapper,
}:

rustPlatform.buildRustPackage rec {
  pname = "ra";
  version = "0.1.0";
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "DiogoAlbq";
    repo = "Ra";
    rev = "v${version}";
    hash = "sha256-BxCJnraxotrg00FRp9t3OvBzTLahHnxfwJrJyT1qaek=";
  };

  cargoLock = {
    lockFile = ./Cargo.lock;
  };

  nativeBuildInputs = [
    pkg-config
    makeWrapper
  ];

  buildInputs = [
    openssl
    vulkan-loader
    wayland
    libxcb
    libxkbcommon
  ];

  cargoBuildFlags = [
    "--workspace"
    "--exclude"
    "ra-dll"
  ];

  postInstall = ''
    install -Dm755 bin/ra $out/bin/ra

    wrapProgram $out/bin/ra \
      --prefix PATH : ${
        lib.makeBinPath [
          bash
          coreutils
          gawk
          gnugrep
          gnused
        ]
      }

    install -Dm644 ra.conf.example $out/share/ra/ra.conf.example
  '';

  meta = {
    description = "Steam launch wrapper and telemetry/tuning suite for NVIDIA GPUs on Linux";
    longDescription = ''
      Ra is a Steam launch wrapper and GPU tuning/telemetry suite for Linux,
      supporting NVIDIA, AMD, and Intel GPUs with profile composition,
      Gamescope integration, and optional Vulkan HUD overlay.
    '';
    homepage = "https://github.com/DiogoAlbq/Ra";
    license = lib.licenses.gpl3Plus;
    platforms = lib.platforms.linux;
    mainProgram = "ra";
    maintainers = [ ];
  };
}
