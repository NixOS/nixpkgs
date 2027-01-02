{
  lib,
  stdenv,
  rustPlatform,
  fetchFromGitHub,

  # nativeBuildInputs
  libcosmicAppHook,
  just,

  # buildInputs
  openssl,

  nix-update-script,
}:

rustPlatform.buildRustPackage {
  pname = "forecast";
  version = "0-unstable-2026-12-06";
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "cosmic-ext-orbit";
    repo = "cosmic-ext-forecast";
    rev = "d4665408204d7a9a2cc12750f95da9189b88d8a3";
    hash = "sha256-ki+nwhs4MQ+cMi94VGOBqfdWfPD70ouLSDVIMTH1Eu8=";
  };

  cargoHash = "sha256-ZfK3CBpPWaldqR/dd2kbZDYAiVvoGjNiDVVDPO8bR/M=";

  nativeBuildInputs = [
    libcosmicAppHook
    just
  ];

  dontUseJustBuild = true;
  dontUseJustCheck = true;

  buildInputs = [ openssl ];

  justFlags = [
    "--set"
    "prefix"
    (placeholder "out")
    "--set"
    "bin-src"
    "target/${stdenv.hostPlatform.rust.cargoShortTarget}/release/cosmic-ext-forecast"
  ];

  passthru = {
    updateScript = nix-update-script {
      extraArgs = [
        "--version"
        "branch=HEAD"
      ];
    };
  };

  meta = {
    description = "Weather app written in rust and libcosmic";
    homepage = "https://github.com/cosmic-ext-orbit/cosmic-ext-forecast";
    license = lib.licenses.gpl3Only;
    maintainers = with lib.maintainers; [
      GaetanLepage
      HeitorAugustoLN
    ];
    platforms = lib.platforms.linux;
    mainProgram = "cosmic-ext-forecast";
  };
}
