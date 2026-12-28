{
  lib,
  buildGoModule,
  fetchFromGitHub,
  nix-update-script,
  sqlite,
  versionCheckHook,
}:

buildGoModule (finalAttrs: {
  pname = "vitess";
  version = "24.0.6";

  src = fetchFromGitHub {
    owner = "vitessio";
    repo = "vitess";
    tag = "v${finalAttrs.version}";
    hash = "sha256-K9+XFbV40nOhk/7c43rodgU0eSOA++ueel2nEk7lA48=";
  };

  vendorHash = "sha256-lpQgC2RHkmgGD5XDrSIG8iYstmfJ0s8u7Deb8zsSqj8=";

  buildInputs = [ sqlite ];

  subPackages = [ "go/cmd/..." ];

  # integration tests require access to syslog and root
  doCheck = false;

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;

  passthru.updateScript = nix-update-script { };

  __structuredAttrs = true;

  meta = {
    homepage = "https://vitess.io/";
    changelog = "https://github.com/vitessio/vitess/releases/tag/v${finalAttrs.version}";
    description = "Database clustering system for horizontal scaling of MySQL";
    license = lib.licenses.asl20;
    mainProgram = "vtctldclient";
    maintainers = with lib.maintainers; [ kamadorueda ];
  };
})
