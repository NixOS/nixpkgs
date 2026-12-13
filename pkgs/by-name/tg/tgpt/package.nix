{
  lib,
  buildGoModule,
  fetchFromGitHub,
  libx11,
}:

buildGoModule (finalAttrs: {
  pname = "tgpt";
  version = "2.17.0";

  src = fetchFromGitHub {
    owner = "aandrew-me";
    repo = "tgpt";
    tag = "v${finalAttrs.version}";
    hash = "sha256-6+0JtR4nN9xzvwaIX0ml6NQF/H2i+HGCORurmpyI8lk=";
  };

  vendorHash = "sha256-DgoQLgBiYaTHcpY/NscgHjUBzZ065EAdhEc3EYEAJvk=";

  buildInputs = [ libx11 ];

  ldflags = [ "-s" ];

  __darwinAllowLocalNetworking = true;

  checkFlags =
    let
      skippedTests = [
        "TestDetectPackageManager/Scoop_on_Windows"
        "TestDetectPackageManager/Chocolatey_on_Windows"
        "TestRequest"
      ];
    in
    [ "-skip=^${builtins.concatStringsSep "$|^" skippedTests}$" ];

  meta = {
    description = "ChatGPT in terminal without needing API keys";
    homepage = "https://github.com/aandrew-me/tgpt";
    changelog = "https://github.com/aandrew-me/tgpt/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.gpl3Only;
    maintainers = with lib.maintainers; [ fab ];
    mainProgram = "tgpt";
  };
})
