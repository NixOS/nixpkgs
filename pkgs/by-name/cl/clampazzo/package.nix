{
  lib,
  rustPlatform,
  fetchFromGitLab,
  just,
  nix-update-script,
}:
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "clampazzo";
  # Use unstable for fixed systemd service
  version = "0.2.0-unstable-2026-12-11";

  src = fetchFromGitLab {
    domain = "gitlab.nura.eco";
    owner = "nura";
    repo = "clampazzo";
    rev = "8b55655eb71ecd4ec2a5dfb95111f4a630d81e57";
    hash = "sha256-lXYdXoxLq0aXuSKf3zHuXUm8OEUoAIyKJInm0eoUEus=";
  };

  cargoHash = "sha256-kzhB5QXoTdwrIAniJiupRKwCpgtCesqgy3M0+4rQsAg=";

  strictDeps = true;
  __structuredAttrs = true;

  nativeBuildInputs = [
    just
  ];

  installPhase = ''
    runHook preInstall

    PREFIX="$out" just install

    runHook postInstall
  '';

  passthru = {
    updateScript = nix-update-script { extraArgs = [ "--version=branch" ]; };
  };

  meta = {
    description = "Deamon for increasing UI responsiveness";
    homepage = "https://gitlab.nura.eco/nura/clampazzo";
    license = lib.licenses.gpl3Plus;
    maintainers = with lib.maintainers; [ ungeskriptet ];
    mainProgram = "clampazzo";
  };
})
