{
  buildGo127Module,
  fetchFromGitHub,
  lib,
  versionCheckHook,
}:
buildGo127Module (finalAttrs: {
  pname = "supervisord";
  version = "0.7.7";

  src = fetchFromGitHub {
    owner = "ochinchina";
    repo = "supervisord";
    tag = "v${finalAttrs.version}";
    hash = "sha256-edB/1/wWfWbDDqdhHItlzyetMTnVx9RXTVOhCXQqQ/M=";
  };

  __structuredAttrs = true;

  proxyVendor = true;
  vendorHash = "sha256-zZVl2vsXpjcrxkio09FEa9JjHxP4Qrc3EUmTFdH+2K0=";

  preBuild = "go mod tidy";
  subPackages = [ "." ];

  doInstallCheck = true;
  nativeInstallCheckInputs = [ versionCheckHook ];
  versionCheckProgramArg = "version";

  meta = {
    homepage = "https://github.com/ochinchina/supervisord";
    description = "Process supervisor tool, rewritten from Python in Golang";
    changelog = "https://github.com/ochinchina/supervisord/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
    mainProgram = "supervisord";
    maintainers = with lib.maintainers; [ EpicEric ];
    platforms = lib.platforms.linux;
  };
})
