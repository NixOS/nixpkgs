{
  lib,
  buildGoModule,
  fetchFromGitHub,
  nix-update-script,
}:

buildGoModule (finalAttrs: {
  __structuredAttrs = true;

  pname = "sshamble";
  version = "0.5.2";

  src = fetchFromGitHub {
    owner = "runZeroInc";
    repo = "sshamble";
    tag = "v${finalAttrs.version}";
    hash = "sha256-B5vllE+pcj4bD0lNc3yI+c2vJQQjrWuqweyS3OG6U3M=";
  };

  vendorHash = "sha256-pEUKpmsKiMi6xITyatM67Nc9aSXjKORNhQvkLBHyQmo=";

  # Disabled because tests rely on network requests
  disabledTests = [
    "TestCacheBasics"
  ];
  checkFlags = [
    "-skip=${lib.concatStringsSep "|" finalAttrs.disabledTests}"
  ];

  passthru.updateScript = nix-update-script { };
  meta = {
    description = "SSH-protocol pentesting utility";
    homepage = "https://github.com/runZeroInc/sshamble";
    license = lib.licenses.bsd2;
    maintainers = [ lib.maintainers.YoshiRulz ];
    mainProgram = "sshamble";
  };
})
