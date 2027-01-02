{
  lib,
  buildGoModule,
  fetchFromGitHub,
  nix-update-script,
  versionCheckHook,
  writableTmpDirAsHomeHook,
}:

buildGoModule (finalAttrs: {
  pname = "noca";
  version = "0.0.2";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "NVIDIA";
    repo = "NOCA";
    tag = "v${finalAttrs.version}";
    hash = "sha256-sljOQJglH+/R7Hx31aPel0XJRQwNTROaGrhWss/P/ho=";
  };

  vendorHash = "sha256-uYNBeAXXHFVmtfTRE6u4sMQlhN1cL+ampnFXmoyN9n0=";

  subPackages = [ "." ];

  ldflags = [
    "-s"
    "-w"
    "-X=github.com/NVIDIA/NOCA/internal/buildinfo.Version=${finalAttrs.version}"
  ];

  postInstall = ''
    mv $out/bin/NOCA $out/bin/noca
  '';

  nativeInstallCheckInputs = [
    versionCheckHook
    writableTmpDirAsHomeHook
  ];
  versionCheckKeepEnvironment = [ "HOME" ];
  versionCheckProgramArg = "version";
  doInstallCheck = true;

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "CLI for NVIDIA-Labs Open Computer Agent (NOCA)";
    homepage = "https://github.com/NVIDIA/NOCA";
    changelog = "https://github.com/NVIDIA/NOCA/blob/v${finalAttrs.version}/CHANGELOG.md";
    license = lib.licenses.asl20;
    maintainers = [ ];
    mainProgram = "noca";
  };
})
