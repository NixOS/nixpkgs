{
  fetchFromGitHub,
  lib,
  nix-update-script,
  rustPlatform,
  pkg-config,
  aws-lc,
  versionCheckHook,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "scalable-cli";
  version = "1.4.0";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "ScalableCapital";
    repo = "scalable-cli";
    tag = "v${finalAttrs.version}";
    hash = "sha256-LE2v1rsOSuODrWZsCWeiCj8FcjWE33ZAMxKkOUO5Nxs=";
  };

  cargoHash = "sha256-ZGwvaKC6L3QuCWY3xrkdJ0q51ZjHJvfTrnVXc72RcjI=";

  buildFeatures = [ "channel-prod" ];

  # Tests are written against internal dev-channel configuration and fail
  # when built with the channel-prod feature
  doCheck = false;

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;

  nativeBuildInputs = [ pkg-config ];

  buildInputs = [ aws-lc ];

  passthru = {
    updateScript = nix-update-script { };
  };

  meta = {
    description = "Scalable Capital CLI";
    homepage = "https://github.com/ScalableCapital/scalable-cli";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ jonasfranke ];
    mainProgram = "sc";
    platforms = lib.platforms.linux;
  };
})
