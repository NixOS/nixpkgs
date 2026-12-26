{
  lib,
  fetchFromGitHub,
  rustPlatform,
  installShellFiles,
  nix-update-script,
}:
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "dnsi";
  version = "0.2.0-unstable-2026-08-06";
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "NLnetLabs";
    repo = "dnsi";
    rev = "1d30d25a15e5ea29f1af93f144623faef1b9693d";
    hash = "sha256-GLDHoGMMyne7u/RzM+7fsn18dsUABCbPMoigfVvaQhQ=";
  };

  nativeBuildInputs = [ installShellFiles ];

  cargoHash = "sha256-kwPP4adSCw9yDeakN+N6zr11TqoKb/89E/STix4WWdA=";

  postInstall = ''
    installManPage doc/*.1
  '';

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Command line tool to investigate the Domain Name System";
    mainProgram = "dnsi";
    homepage = "https://nlnetlabs.nl/projects/domain/dnsi/";
    changelog = "https://github.com/NLnetLabs/dnsi/blob/${finalAttrs.src.rev}/Changelog.md";
    license = lib.licenses.bsd3;
    maintainers = [ lib.maintainers.skyesoss ];
  };
})
