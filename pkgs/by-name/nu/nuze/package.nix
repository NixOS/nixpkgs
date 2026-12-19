{
  lib,
  fetchFromGitHub,
  rustPlatform,
  pkg-config,
  libgit2,
  zstd,
  openssl,
  sqlite,
  versionCheckHook,
  nix-update-script,
  testers,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "nuze";
  version = "0.5.2";

  src = fetchFromGitHub {
    owner = "ZettaScaleLabs";
    repo = "nuze";
    tag = "v${finalAttrs.version}";
    hash = "sha256-XSyqzcvLiMcHTRDL+E265awxFpAT9Hrvu5DBxVDZM14=";
  };

  cargoHash = "sha256-g1MAUJ/6/3yyfKrIkGSAQTTRc2BWvi0CQdKFrFa8mTc=";

  buildInputs = [
    libgit2
    openssl
    sqlite
    zstd
  ];

  nativeBuildInputs = [
    pkg-config
  ];

  __structuredAttrs = true;
  strictDeps = true;

  env = {
    OPENSSL_NO_VENDOR = true;
  };

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;

  passthru = {
    updateScript = nix-update-script { };
    tests = {
      version = testers.testVersion {
        package = finalAttrs.finalPackage;
      };
      help = testers.runCommand {
        name = "nuze-help";
        buildInputs = [ finalAttrs.finalPackage ];
        script = ''
          nuze --help
          touch $out
        '';
      };
    };
  };

  meta = {
    description = "Nu shell for Zenoh";
    homepage = "https://github.com/ZettaScaleLabs/nuze";
    changelog = "https://github.com/ZettaScaleLabs/nuze/releases/tag/v${finalAttrs.version}";
    license = with lib.licenses; [
      epl20
      asl20
    ];
    maintainers = with lib.maintainers; [ guelakais ];
    mainProgram = "nuze";
  };
})
