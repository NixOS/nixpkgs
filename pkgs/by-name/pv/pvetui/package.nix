{
  lib,
  buildGoModule,
  fetchFromGitHub,
  nix-update-script,
}:

buildGoModule (finalAttrs: {
  pname = "pvetui";
  version = "1.4.6";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "devnullvoid";
    repo = "pvetui";
    tag = "v${finalAttrs.version}";
    hash = "sha256-FW1UDh9k+fmvECRkSDhcYdCuEe4cC1cBXqb2S2laVEw=";
  };

  vendorHash = "sha256-ZnOmBBt8gDFh8Lg70GQz6VUT+MrdCHXY81wfccEP2Lk=";

  subPackages = [ "cmd/pvetui" ];

  ldflags = [
    "-s"
    "-w"
    "-X github.com/devnullvoid/pvetui/internal/version.version=${finalAttrs.version}"
    "-X github.com/devnullvoid/pvetui/internal/version.commit=${finalAttrs.src.tag}"
    "-X github.com/devnullvoid/pvetui/internal/version.buildDate=1970-01-01T00:00:00Z"
  ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Terminal UI for Proxmox Virtual Environment";
    homepage = "https://pvetui.org/";
    changelog = "https://github.com/devnullvoid/pvetui/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ miniharinn ];
    mainProgram = "pvetui";
  };
})
