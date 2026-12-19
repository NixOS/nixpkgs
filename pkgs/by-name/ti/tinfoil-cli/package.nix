{
  lib,
  buildGoModule,
  fetchFromGitHub,
  nix-update-script,
}:

buildGoModule (finalAttrs: {
  pname = "tinfoil-cli";
  version = "0.19.40";

  src = fetchFromGitHub {
    owner = "tinfoilsh";
    repo = "tinfoil-cli";
    tag = "v${finalAttrs.version}";
    hash = "sha256-duXaQmMV803MSRPjx+gwc0AuSR1DlPKMN/Q8NY7xeXg=";
  };

  vendorHash = "sha256-Hvt4XjR0DJwptvQRd5QCCbNl06VlsB8bYEQFUBnr3EU=";

  # AttestationVerifySEV requires net. SelfUpdateRejectsUnsafeTargets matching regex requires setuid/setgid
  checkFlags = [
    "-skip=TestAttestationVerifySEV|TestSelfUpdateRejectsUnsafeTargets/[gu]rwxr-xr-x"
  ];

  postInstall = ''
    mv $out/bin/tinfoil-cli $out/bin/tinfoil
  '';

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Command-line interface for making verified HTTP requests to Tinfoil enclaves and validating attestation documents";
    homepage = "https://github.com/tinfoilsh/tinfoil-cli";
    changelog = "https://github.com/tinfoilsh/tinfoil-cli/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.asl20;
    maintainers = [ lib.maintainers.haylin ];
    mainProgram = "tinfoil";
  };
})
