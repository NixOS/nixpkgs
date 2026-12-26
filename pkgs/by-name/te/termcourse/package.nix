{
  lib,
  buildGoModule,
  fetchFromGitHub,
  versionCheckHook,
  nix-update-script,
}:

buildGoModule (finalAttrs: {
  pname = "termcourse";
  version = "0.10.0";
  __structuredAttrs = true;
  __darwinAllowLocalNetworking = true;

  src = fetchFromGitHub {
    owner = "merefield";
    repo = "termcourse";
    tag = "v${finalAttrs.version}";
    hash = "sha256-80sThsl4Xd5aQKbV45B37xtVRQab8RKalGbVItujjak=";
  };

  vendorHash = "sha256-ulw9WYZjYitFsQmRytRCThWOWosrm0OnqYdr2P+Jx3I=";

  ldflags = [
    "-s"
    "-w"
    "-X=github.com/merefield/termcourse.buildVersion=${finalAttrs.version}"
    "-X=github.com/merefield/termcourse/internal/update.releaseBuild=true"
  ];

  # internal/update tests expect releaseBuild not to be set via ldflags
  preCheck = ''
    unset ldflags
  '';

  doInstallCheck = true;
  nativeInstallCheckInputs = [ versionCheckHook ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Terminal client for Discourse with anonymous browsing, API key authentication, password and email-code login with MFA support, and browser sign-in including SSO";
    homepage = "https://github.com/merefield/termcourse";
    changelog = "https://github.com/merefield/termcourse/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ drupol ];
    mainProgram = "termcourse";
  };
})
