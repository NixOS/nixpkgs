{
  lib,
  aws-lc,
  pkg-config,
  sqlite,
  xz,
  zstd,
  fetchFromGitHub,
  rustPlatform,
  nix-update-script,
  versionCheckHook,
  writableTmpDirAsHomeHook,
  cacert,
  gitMinimal,
}:
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "provenant";
  version = "1.0.20";
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "getprovenant";
    repo = "provenant";
    tag = "v${finalAttrs.version}";
    hash = "sha256-qyKVBMvWIAYOP8M9P0xakVxgEI7qyosnD7Y7Ruzc/Sc=";
  };

  cargoHash = "sha256-iMJqtDKnYR4AvItfePVF3aYL4fU+ei9Jak4nZgLrguU=";

  nativeBuildInputs = [ pkg-config ];
  buildInputs = [
    aws-lc
    sqlite
    xz
    zstd
  ];

  # The test suite takes a long time, so run it in passthru.tests
  doCheck = false;
  nativeCheckInputs = [
    cacert
    gitMinimal
    writableTmpDirAsHomeHook
  ];

  # The tests need log messages enabled
  preCheck = ''
    unset RUST_LOG
  '';

  doInstallCheck = true;
  nativeInstallCheckInputs = [ versionCheckHook ];

  passthru = {
    tests.cargo = finalAttrs.finalPackage.overrideAttrs (prevAttrs: {
      doCheck = true;
      doInstallCheck = false;
      dontBuild = true;
      dontFixup = true;
      cargoCheckType = "debug";
      installPhase = "touch $out";
      passthru = removeAttrs prevAttrs.passthru [ "tests" ];

      env = prevAttrs.env or { } // {
        CARGO_PROFILE_DEV_DEBUG = "0";
      };
    });
    updateScript = nix-update-script { };
  };

  meta = {
    description = "Fast scanner for licenses, copyrights, package metadata, SBOMs, and provenance data";
    homepage = "https://getprovenant.dev/";
    changelog = "https://github.com/getprovenant/provenant/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.asl20;
    mainProgram = "provenant";
    maintainers = [ lib.maintainers.skyesoss ];
  };
})
