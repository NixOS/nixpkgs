{
  lib,
  buildGoModule,
  fetchFromGitHub,
  nix-update-script,
  versionCheckHook,
  writableTmpDirAsHomeHook,
}:

buildGoModule (finalAttrs: {
  pname = "ionosctl";
  version = "6.10.5";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "ionos-cloud";
    repo = "ionosctl";
    tag = "v${finalAttrs.version}";
    hash = "sha256-lyUJeGsV7pyhm4auAFwkL9MIH8rhLyn7b9LjYz5aW3k=";
  };

  vendorHash = null;

  subPackages = [ "." ];

  ldflags = [
    "-s"
    "-w"
    "-X=github.com/ionos-cloud/ionosctl/v6/internal/version.Version=${finalAttrs.version}"
    "-X=github.com/ionos-cloud/ionosctl/v6/internal/version.Label=release"
  ];

  nativeInstallCheckInputs = [
    versionCheckHook
    writableTmpDirAsHomeHook
  ];
  versionCheckKeepEnvironment = [ "HOME" ];
  versionCheckProgramArg = "version";
  doInstallCheck = true;

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "CLI tool to manage your IONOS Cloud resources";
    homepage = "https://github.com/ionos-cloud/ionosctl";
    changelog = "https://github.com/ionos-cloud/ionosctl/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.asl20;
    maintainers = [ lib.maintainers.p-alik ];
    mainProgram = "ionosctl";
    platforms = lib.platforms.unix;
  };
})
