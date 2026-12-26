{
  lib,
  rustPlatform,
  fetchFromGitHub,
}:
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "niri-sidebar";
  version = "0.5.0";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "Vigintillionn";
    repo = "niri-sidebar";
    tag = "v${finalAttrs.version}";
    hash = "sha256-sOGbJUTzZrfCYWT0Rae0HIuPt1i2UaAhZBiV+jI1HVI=";
  };

  cargoHash = "sha256-rM4FJx4Hbb3TpJYOoBDuCyiGQ1yXqWWTsVeT56uu9Aw=";

  meta = {
    description = "Lightweight, external sidebar manager for the Niri window manager";
    homepage = "https://github.com/Vigintillionn/niri-sidebar";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ fin444 ];
    mainProgram = "niri-sidebar";
    platforms = lib.platforms.linux;
  };
})
