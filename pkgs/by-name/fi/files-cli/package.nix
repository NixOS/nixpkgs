{
  lib,
  fetchFromGitHub,
  buildGoModule,
  versionCheckHook,
}:

buildGoModule (finalAttrs: {
  pname = "files-cli";
  version = "2.15.650";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    repo = "files-cli";
    owner = "files-com";
    tag = "v${finalAttrs.version}";
    hash = "sha256-l+9R5QmanlzXPZBEMoYAZ8VO9/384M5AR95e6RV9LNs=";
  };

  vendorHash = "sha256-O5FyOv1YLANKsljbCbuxbVy7bkBPX2T+o88DaUD8kgE=";

  ldflags = [
    "-s"
    "-X main.version=${finalAttrs.version}"
  ];

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;

  meta = {
    description = "Files.com Command Line App for Windows, Linux, and macOS";
    homepage = "https://developers.files.com";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ kashw2 ];
    mainProgram = "files-cli";
  };

})
