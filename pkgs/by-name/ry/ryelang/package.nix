{
  lib,
  buildGoModule,
  fetchFromGitHub,
  nix-update-script,
}:

buildGoModule (finalAttrs: {
  pname = "ryelang";
  version = "0.2.88";
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "refaktor";
    repo = "rye";
    tag = "v${finalAttrs.version}";
    hash = "sha256-d8JUybRkSWyNrsq+nFwQMfjX8QUf3WKSrACYYA+YgIo=";
  };

  vendorHash = "sha256-57S2FQ9mUfrl6mbnzQ8W4dlpEnAa9ZNDQSXjcVM7hcI=";

  subPackages = [ "." ];

  ldflags = [
    "-s"
    "-w"
    "-X"
    "github.com/refaktor/rye/runner.Version=${finalAttrs.version}"
  ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "High-level, dynamic programming language inspired by Rebol, Factor, Linux shells, and Go";
    homepage = "https://ryelang.org/";
    changelog = "https://github.com/refaktor/rye/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.bsd3;
    maintainers = with lib.maintainers; [ amadejkastelic ];
    mainProgram = "rye";
  };
})
