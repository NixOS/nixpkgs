{
  aws-lc,
  fetchFromGitHub,
  lib,
  nix-update-script,
  pkg-config,
  rustPlatform,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  __structuredAttrs = true;

  pname = "octo";
  version = "2026.12.18";

  src = fetchFromGitHub {
    owner = "winters27";
    repo = "octo";
    tag = finalAttrs.version;
    hash = "sha256-r/xTrcGMU4+nlgmbzDD/H6enjjdNCc14DC3ekTWXys8=";
  };

  cargoLock.lockFile = ./Cargo.lock;

  strictDeps = true;

  nativeBuildInputs = [ pkg-config ];
  buildInputs = [ aws-lc ];

  env = {
    OCTO_VERSION = finalAttrs.version;
    CARGO_PROFILE_RELEASE_LTO = "off";
  };

  cargoBuildFlags = [
    "--package"
    "octo"
    "--bin"
    "octo"
    "--config"
    "profile.release.package.octo.codegen-units=1"
  ];

  doCheck = false;

  postInstall = ''
    cp -r wwwroot Assets "$out/share/octo/"
  '';

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Self-hosted music server with discovery, streaming and downloads";
    homepage = "https://octoplayer.app";
    changelog = "https://github.com/winters27/octo/releases/tag/${finalAttrs.version}";
    license = lib.licenses.gpl3Only;
    mainProgram = "octo";
    platforms = lib.platforms.linux;
  };
})
