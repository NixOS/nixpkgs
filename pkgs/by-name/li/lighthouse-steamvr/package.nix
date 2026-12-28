{
  fetchFromGitHub,
  lib,
  rustPlatform,
  pkg-config,
  dbus,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "Lighthouse";
  version = "2.2.0";

  src = fetchFromGitHub {
    owner = "ShayBox";
    repo = "Lighthouse";
    rev = finalAttrs.version;
    hash = "sha256-WlzGIBW0ptay4MnFPfwhdnggSGitkByCDWkz8s2l4Js=";
  };

  cargoHash = "sha256-vHjfNJzQetr+yKBQlEzxyQea60P+lfVBx/O9FX0/gB8=";

  nativeBuildInputs = [ pkg-config ];

  buildInputs = [ dbus ];
  buildFeatures = [ "cli" ];

  meta = {
    description = "VR Lighthouse power state management";
    homepage = "https://github.com/ShayBox/Lighthouse";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ bddvlpr ];
    mainProgram = "lighthouse";
  };
})
