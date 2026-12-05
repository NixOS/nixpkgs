{
  lib,
  buildGoModule,
  fetchFromGitHub,
  installShellFiles,
  versionCheckHook,
}:

buildGoModule (finalAttrs: {
  pname = "asciidraw";
  version = "0.5.0";

  src = fetchFromGitHub {
    owner = "wkoszek";
    repo = "asciidraw";
    tag = "v${finalAttrs.version}";
    hash = "sha256-vPoeac+TlYxA7A068jQKOJWJkUFS2eO57auMj7TuqrY=";
  };

  vendorHash = "sha256-1aPEDdlP4kNQYmLF0GUll4q7dNPOYCcuhYnYVofLDrg=";

  ldflags = [
    "-s"
    "-w"
    "-X main.version=${finalAttrs.version}"
  ];

  nativeBuildInputs = [ installShellFiles ];

  postInstall = ''
    installManPage asciidraw.1
  '';

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;
  versionCheckProgramArg = "--version";

  meta = {
    description = "Terminal drawing tool for boxes, arrows, tables and mockups, saved as plain text";
    homepage = "https://github.com/wkoszek/asciidraw";
    changelog = "https://github.com/wkoszek/asciidraw/blob/v${finalAttrs.version}/CHANGELOG.md";
    license = lib.licenses.bsd2;
    maintainers = with lib.maintainers; [ wkoszek ];
    mainProgram = "asciidraw";
  };
})
