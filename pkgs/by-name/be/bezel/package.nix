{
  lib,
  fetchFromGitHub,
  rustPlatform,
  pkg-config,
  udev,
  runtimeShellPackage,
  libnotify,
  nix-update-script,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "bezel";
  version = "1.3.0";
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "Indra55";
    repo = "bezel";
    tag = "v${finalAttrs.version}";
    hash = "sha256-BZzApm1hYUggApIvyDr1RNhr/DtzPspGfpNE28v93Kc=";
  };

  cargoHash = "sha256-MMbV2hlNCnKH2gIHZfALDlRRqk+DbyqosSPcGxHnxyU=";

  nativeBuildInputs = [ pkg-config ];
  buildInputs = [ udev ];

  postPatch = ''
    substituteInPlace src/dispatcher.rs \
      --replace-fail '"sh"' '"${lib.getExe' runtimeShellPackage "sh"}"' \
      --replace-fail '"notify-send"' '"${lib.getExe' libnotify "notify-send"}"'
  '';

  postInstall = ''
    install -Dm644 config.toml.example \
      $out/share/doc/bezel/config.toml.example
  '';

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Linux daemon for configurable trackpad edge gestures";
    homepage = "https://github.com/Indra55/bezel";
    changelog = "https://github.com/Indra55/bezel/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.gpl3Plus;
    maintainers = [ lib.maintainers.Indra55 ];
    mainProgram = "bezel";
    platforms = lib.platforms.linux;
  };
})
