{
  fetchFromGitHub,
  buildGoModule,
  lib,
}:

buildGoModule (finalAttrs: {
  pname = "castsponsorskip";
  version = "0.9.0";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "gabe565";
    repo = "CastSponsorSkip";
    tag = "v${finalAttrs.version}";
    hash = "sha256-0HhRDqYc+9mNDlIWHWX+WgDvUFag0fUyXgPoNJaNztE=";
  };

  vendorHash = "sha256-ujrs1DNrM5pdgSy+J9kGZhYF4PWgQE/B+rLmLE3PEDQ=";

  checkFlags =
    let
      skippedTests = [
        "Test_completeCategories" # Requires network access
      ];
    in
    [ "-skip=^${builtins.concatStringsSep "$|^" skippedTests}$" ];

  meta = {
    description = "Skip YouTube sponsorships (and sometimes ads) on all local Google Cast devices";
    homepage = "https://github.com/gabe565/CastSponsorSkip";
    mainProgram = "castsponsorskip";
    changelog = "https://github.com/gabe565/CastSponsorSkip/releases";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [
      wariuccio
    ];
  };
})
