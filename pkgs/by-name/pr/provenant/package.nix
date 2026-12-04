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
  version = "1.0.18";
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "getprovenant";
    repo = "provenant";
    tag = "v${finalAttrs.version}";
    hash = "sha256-W58vJe39GFmuU98+ipTd8hFoe898mZ/jXm8IuK7t0JQ=";
  };

  cargoHash = "sha256-RI2MTIEPyo9JTd3bQWGsPyF1hJN4Q9O35/nQqmlZfK0=";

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
