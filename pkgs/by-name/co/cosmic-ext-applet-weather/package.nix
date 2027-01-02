{
  lib,
  stdenv,
  rustPlatform,
  fetchFromGitHub,
  libcosmicAppHook,
  just,
  aws-lc,
  nix-update-script,
}:
rustPlatform.buildRustPackage {
  pname = "cosmic-ext-applet-weather";
  version = "0-unstable-2026-12-16";

  src = fetchFromGitHub {
    owner = "cosmic-ext-orbit";
    repo = "cosmic-ext-applet-weather";
    rev = "32e41cbcf86b9df2a81365eddbfe2c828afccabe";
    hash = "sha256-KBtYdNBj5n8OzMfrgjL0sgiV0ckV7I2Y0h2rrlWjMyY=";
  };

  cargoHash = "sha256-pR3038cvN3bQuGhOuJ0tbjKdfyfnFK1jhvjKm483X4A=";

  nativeBuildInputs = [
    libcosmicAppHook
    just
  ];

  buildInputs = [
    aws-lc
  ];

  dontUseJustBuild = true;
  dontUseJustCheck = true;

  justFlags = [
    "--set"
    "prefix"
    (placeholder "out")
    "--set"
    "cargo-target-dir"
    "target/${stdenv.hostPlatform.rust.cargoShortTarget}"
  ];

  postInstall = ''
    install -Dm644 data/io.github.cosmic_utils.weather-applet.metainfo.xml -t $out/share/metainfo
  '';

  passthru.updateScript = nix-update-script {
    extraArgs = [
      "--version"
      "branch=HEAD"
    ];
  };

  meta = {
    description = "Simple weather info applet for COSMIC";
    homepage = "https://github.com/cosmic-ext-orbit/cosmic-ext-applet-weather";
    license = lib.licenses.gpl3Only;
    mainProgram = "cosmic-ext-applet-weather";
    maintainers = with lib.maintainers; [ HeitorAugustoLN ];
    platforms = lib.platforms.linux;
  };
}
