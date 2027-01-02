{
  lib,
  rustPlatform,
  fetchFromGitHub,
  makeWrapper,
  nix-update-script,
  pkg-config,
  pam,
  wayland,
  libxkbcommon,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "veila";
  version = "0.6.0";
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "naurissteins";
    repo = "Veila";
    tag = finalAttrs.version;
    hash = "sha256-4DOxOEv8jS2VSjD7/FAzV9cutJDQxyAId2eEhTJJwIs=";
  };

  cargoHash = "sha256-l5lD5GLBMhptuV+sxC+KlnhTvVDWaVQC/MWB4M8mb2A=";

  nativeBuildInputs = [
    makeWrapper
    pkg-config
  ];

  buildInputs = [
    pam
    wayland
    libxkbcommon
  ];

  cargoBuildFlags = [ "--workspace" ];

  postInstall = ''
    pushd assets
    for assetDir in fonts icons systemd themes; do
      find "$assetDir" -type d -exec install -d "$out/share/veila/{}" ';'
      find "$assetDir" -type f -exec install -Dm644 "{}" "$out/share/veila/{}" ';'
    done
    popd

    wrapProgram "$out/bin/veila" \
      --set VEILA_ASSET_DIR "$out/share/veila"
  '';

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Screen locker for Wayland compositors";
    homepage = "https://naurissteins.com/veila";
    license = lib.licenses.gpl3Plus;
    maintainers = with lib.maintainers; [ naurissteins ];
    platforms = lib.platforms.linux;
    mainProgram = "veila";
  };
})
