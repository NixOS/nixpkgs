{
  lib,
  fetchFromGitLab,
  rustPlatform,
  pkg-config,
  wrapGAppsHook4,
  gtk4,
  libadwaita,
  nix-update-script,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "sensorbox";
  version = "0.2.0";

  __structuredAttrs = true;

  src = fetchFromGitLab {
    owner = "solderchef";
    repo = "sensorbox";
    rev = "v${finalAttrs.version}";
    hash = "sha256-UNfdIzrXXHaCTJIMAytvqJPsDkdM9taI3gnyj6KfvBs=";
  };

  cargoHash = "sha256-KwxNVY7uTptXhNHOjMDDERPbIBIeArJlao92PL6uiec=";

  nativeBuildInputs = [
    pkg-config
    wrapGAppsHook4
  ];

  buildInputs = [
    gtk4
    libadwaita
  ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Linux sensor recorder with IIO and Qualcomm SSC backends";
    homepage = "https://gitlab.com/solderchef/sensorbox";
    license = lib.licenses.gpl3Plus;
    maintainers = with lib.maintainers; [ phodina ];
    mainProgram = "sensorbox";
    platforms = lib.platforms.linux;
  };
})
