{
  lib,
  buildGoModule,
  fetchFromGitHub,
  gitMinimal,
  makeWrapper,
  nix-update-script,
  versionCheckHook,
}:

buildGoModule (finalAttrs: {
  pname = "titus";
  version = "1.3.1";

  __structuredAttrs = true;
  __darwinAllowLocalNetworking = true;

  src = fetchFromGitHub {
    owner = "praetorian-inc";
    repo = "titus";
    tag = "v${finalAttrs.version}";
    hash = "sha256-FwGTjXq5VGBCdOOuY4GQK/IC348zSzrVf/LyM60IgK0=";
  };

  vendorHash = "sha256-CSJSOjBR6cZf2/ZczkFZDO8v3mO4AMArRasJLTt1yTM=";

  ldflags = [
    "-s"
    "-X=main.version=${finalAttrs.version}"
  ];

  nativeBuildInputs = [
    gitMinimal
    makeWrapper
  ];

  nativeInstallCheckInputs = [ versionCheckHook ];

  doInstallCheck = true;

  versionCheckProgramArg = "version";

  postFixup = ''
    wrapProgram $out/bin/titus --prefix PATH : ${lib.makeBinPath [ gitMinimal ]}
  '';

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Tool to scan for secrets";
    homepage = "https://github.com/praetorian-inc/titus";
    changelog = "https://github.com/praetorian-inc/titus/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ fab ];
    mainProgram = "titus";
  };
})
