{
  lib,
  rustPlatform,
  fetchFromGitHub,
  buildPackages,
  cargo-c,
  stdenv,
  testers,
  validatePkgConfig,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "resvg";
  version = "0.51.0";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "linebender";
    repo = "resvg";
    rev = "v${finalAttrs.version}";
    hash = "sha256-DrnUc538ZoUIg+Rg3v1+CMFEdW6StjdQfYC0vjNQy3k=";
  };

  cargoHash = "sha256-GWdP3R36YGZeu///XEHLuRMT6jqgH5ogWk4/tLzDJY4=";

  outputs = [
    "out"
    "dev"
  ];

  cargoBuildFlags = [
    "--package=resvg"
    "--package=resvg-capi"
    "--package=usvg"
  ];

  nativeBuildInputs = [
    cargo-c
    validatePkgConfig
  ];

  postBuild = ''
    ${buildPackages.rust.envVars.setEnv} cargo cbuild -p resvg-capi \
      -j $NIX_BUILD_CORES \
      --frozen \
      --release \
      --prefix=$out \
      --includedir=$dev/include \
      --target=${stdenv.hostPlatform.rust.rustcTarget}
  '';

  postInstall = ''
    ${buildPackages.rust.envVars.setEnv} cargo cinstall -p resvg-capi \
      -j $NIX_BUILD_CORES \
      --frozen \
      --release \
      --prefix=$out \
      --includedir=$dev/include \
      --target=${stdenv.hostPlatform.rust.rustcTarget}

    moveToOutput "lib/libresvg.a" "$dev"
  '';

  passthru.tests.pkg-config = testers.testMetaPkgConfig finalAttrs.finalPackage;

  meta = {
    description = "SVG rendering library";
    homepage = "https://github.com/linebender/resvg";
    changelog = "https://github.com/linebender/resvg/blob/v${finalAttrs.version}/CHANGELOG.md";
    license =
      with lib.licenses;
      OR [
        mit
        asl20
      ];
    maintainers = [ lib.maintainers.jopejoe1 ];
    mainProgram = "resvg";
    pkgConfigModules = [ "resvg" ];
  };
})
