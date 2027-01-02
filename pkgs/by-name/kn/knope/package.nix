{
  aws-lc,
  fetchFromGitHub,
  git,
  lib,
  libgit2_2,
  nix-update-script,
  pkg-config,
  rustPlatform,
  versionCheckHook,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "knope";
  version = "0.24.1";

  src = fetchFromGitHub {
    owner = "knope-dev";
    repo = "knope";
    tag = "knope/v${finalAttrs.version}";
    hash = "sha256-g13tyOJ4esUsKh6kmzMPcHAB8VpEEHUhOON9LraAQpk=";
  };

  cargoHash = "sha256-Mwu/jUZu9W9t8P93DsJDnUI6y3BTe7yDRWubTLTJnQo=";

  nativeBuildInputs = [ pkg-config ];

  buildInputs = [
    aws-lc
    libgit2_2
  ];

  nativeCheckInputs = [ git ];
  nativeInstallCheckInputs = [ versionCheckHook ];

  __structuredAttrs = true;
  doInstallCheck = true;

  passthru.updateScript = nix-update-script {
    extraArgs = [
      "--version-regex"
      "knope/v(.*)"
    ];
  };

  meta = {
    changelog = "https://github.com/knope-dev/knope/blob/${finalAttrs.src.tag}/CHANGELOG.md";
    description = "Automation for changelogs and releases using conventional commits and/or changesets";
    homepage = "https://knope.tech/";
    mainProgram = "knope";
    maintainers = with lib.maintainers; [ mdaniels5757 ];
    license = lib.licenses.mit;
  };
})
