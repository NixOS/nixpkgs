{
  buildGoModule,
  fetchFromGitHub,
  lib,
  nix-update-script,
  stdenv,
  versionCheckHook,
}:
buildGoModule (finalAttrs: {
  pname = "surge-downloader";
  version = "0.13.1";

  src = fetchFromGitHub {
    owner = "SurgeDM";
    repo = "Surge";
    tag = "v${finalAttrs.version}";
    hash = "sha256-L1df3p7Yfqa0yqOXEY2i8Ly/86TccfppkRpw4IwkZKc=";
  };

  vendorHash = "sha256-erB1eTWkTCbWiMBn6yAeEiLMqaeKyJKfw49sa932y8U=";

  subPackages = [ "." ];

  ldflags = [
    "-s"
    "-X github.com/SurgeDM/Surge/cmd.Version=${finalAttrs.version}"
  ];

  postInstall =
    if stdenv.hostPlatform.isDarwin then
      ''
        mv $out/bin/Surge $out/bin/surge.tmp
        mv $out/bin/surge.tmp $out/bin/surge
      ''
    else
      ''
        mv $out/bin/Surge $out/bin/surge
        ln -s $out/bin/surge $out/bin/Surge
      '';

  doInstallCheck = true;
  nativeInstallCheckInputs = [
    versionCheckHook
  ];

  passthru.updateScript = nix-update-script { };

  __darwinAllowLocalNetworking = true;
  __structuredAttrs = true;

  meta = {
    description = "TUI download manager";
    longDescription = ''
      Surge is a blazing fast, open-source terminal (TUI) download manager built in Go.
      Designed for power users who prefer a keyboard-driven workflow. It features a beautiful TUI,
      as well as a background Headless Server and a CLI tool for automation.
    '';
    homepage = "https://github.com/SurgeDM/Surge";
    changelog = "https://github.com/SurgeDM/Surge/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
    mainProgram = "surge";
    maintainers = with lib.maintainers; [ ErmitaVulpe ];
  };
})
