{
  lib,
  rustPlatform,
  mold,
  stdenv,
  fetchFromGitHub,
  nix-update-script,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "microfetch";
  version = "1.2.3";

  src = fetchFromGitHub {
    owner = "NotAShelf";
    repo = "microfetch";
    tag = "v${finalAttrs.version}";
    hash = "sha256-6HinqqKWiZaM5MHVYn2ifFMfgUgWL2/7FF6bMaedLbo=";
  };

  cargoHash = "sha256-kJ8W9CBrVKPOhbefpYXnSyb9OVAAFY16WAwFhzp5J2A=";

  nativeBuildInputs = lib.optionals stdenv.hostPlatform.isLinux [ mold ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Microscopic fetch script in Rust, for NixOS systems";
    homepage = "https://github.com/NotAShelf/microfetch";
    license = lib.licenses.gpl3Only;
    maintainers = with lib.maintainers; [
      nydragon
      NotAShelf
    ];
    mainProgram = "microfetch";
    platforms = lib.platforms.linux ++ [ "aarch64-darwin" ];
  };
})
