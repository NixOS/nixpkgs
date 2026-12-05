{
  lib,
  buildGoModule,
  fetchFromGitHub,
  nix-update-script,
  versionCheckHook,
}:

buildGoModule (finalAttrs: {
  pname = "sharefinder";
  version = "1.5.2";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "vflame6";
    repo = "sharefinder";
    tag = "v${finalAttrs.version}";
    hash = "sha256-ReXreetcS8p58S+wOau+YNu1sCCDplTdBQdHGp7qhXM=";
  };

  vendorHash = "sha256-iyNZzAJGH8Nc3oUuIzQuZVOFbanAz05C9IRs8zobJl4=";

  ldflags = [
    "-s"
    "-X=github.com/vflame6/sharefinder/cmd.VERSION=${finalAttrs.version}"
  ];

  nativeInstallCheckInputs = [ versionCheckHook ];

  doInstallCheck = true;

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Active network shares enumeration tool";
    homepage = "https://github.com/vflame6/sharefinder";
    changelog = "https://github.com/vflame6/sharefinder/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ fab ];
    mainProgram = "sharefinder";
  };
})
