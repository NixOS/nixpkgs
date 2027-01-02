{
  lib,
  buildGoModule,
  fetchFromGitHub,
  nix-update-script,
  versionCheckHook,
}:

buildGoModule (finalAttrs: {
  pname = "mdformat-go";
  version = "1.8.0";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "DrackThor";
    repo = "mdformat";
    tag = "v${finalAttrs.version}";
    hash = "sha256-/h3gKm9sbFG0NE16lfSiSg6QW/zZ/ZMEd1ZxjtZPPRI=";
  };

  vendorHash = "sha256-JFrzxduL0Wr3+CGfAmJbAcaCWRP/vLF6nQWds2aamtw=";

  ldflags = [
    "-s"
    "-X github.com/drackthor/mdformat/internal/version.BuildVersion=v${finalAttrs.version}"
  ];

  nativeInstallCheckInputs = [ versionCheckHook ];

  doInstallCheck = true;

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Markdown formatter applying a configurable, ordered set of rules";
    homepage = "https://github.com/DrackThor/mdformat";
    changelog = "https://github.com/DrackThor/mdformat/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ drackthor ];
    mainProgram = "mdformat";
  };
})
