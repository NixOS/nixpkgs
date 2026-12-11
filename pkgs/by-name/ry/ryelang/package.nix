{
  lib,
  buildGoModule,
  fetchFromGitHub,
  nix-update-script,
}:

buildGoModule (finalAttrs: {
  pname = "ryelang";
  version = "0.2.86";
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "refaktor";
    repo = "rye";
    tag = "v${finalAttrs.version}";
    hash = "sha256-2lyYMTdxDKmw8EXd9G4OLu8ZjBJEnMES7Qvx1IaJ3/8=";
  };

  vendorHash = "sha256-XExmExVxivQhjD8Ttvl4uB03+eqKm4Tj7PqWMKMaXSs=";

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
