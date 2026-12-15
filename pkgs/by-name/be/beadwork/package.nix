{
  lib,
  buildGoModule,
  fetchFromGitHub,
  gitMinimal,
  nix-update-script,
  versionCheckHook,
  writableTmpDirAsHomeHook,
}:

buildGoModule (finalAttrs: {
  pname = "beadwork";
  version = "0.13.3";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "jallum";
    repo = "beadwork";
    tag = "v${finalAttrs.version}";
    hash = "sha256-OtjWkdYtTDNmjfSWAUg0cFJ7B7pnH8lk0S+g42JvHbA=";
  };

  vendorHash = "sha256-LjqZSI7F3C8GyNrPK/BwG9QTmNg89hFAvhUuBjmbHTU=";

  patches = [
    # TestFindAsset's fake release has no linux_arm64 asset
    # https://github.com/jallum/beadwork/pull/155
    ./fix-aarch64-linux-tests.patch
  ];

  subPackages = [ "cmd/bw" ];

  nativeCheckInputs = [
    gitMinimal
    writableTmpDirAsHomeHook
  ];

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;

  preCheck = ''
    git config --global user.email "test@test.com"
    git config --global user.name "Test"
    git config --global init.defaultBranch main
  '';

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Git-native work management for AI coding agents";
    homepage = "https://github.com/jallum/beadwork";
    license = lib.licenses.mit;
    mainProgram = "bw";
    maintainers = with lib.maintainers; [ munksgaard ];
    platforms = lib.platforms.linux ++ lib.platforms.darwin;
  };
})
