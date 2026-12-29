{
  lib,
  rustPlatform,
  fetchFromGitHub,
  cargo-c,
  buildPackages,
  stdenv,
  nix-update-script,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "libdovi";
  version = "3.5.0";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "quietvoid";
    repo = "dovi_tool";
    tag = "libdovi-${finalAttrs.version}";
    hash = "sha256-Gifk4b8ApJzE8BvVJ1gs04qHr1nxwav7+uI86Czb/48=";
  };

  sourceRoot = "${finalAttrs.src.name}/dolby_vision";
  cargoHash = "sha256-NOP11AxotMDQZ4sfqhjkHxzfZ6PV5vlyFXabtPiroe8=";

  nativeBuildInputs = [ cargo-c ];

  buildPhase = ''
    runHook preBuild
    ${buildPackages.rust.envVars.setEnv} cargo cbuild -j $NIX_BUILD_CORES --release --frozen --prefix=${placeholder "out"} --target ${stdenv.hostPlatform.rust.rustcTarget}
    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall
    ${buildPackages.rust.envVars.setEnv} cargo cinstall -j $NIX_BUILD_CORES --release --frozen --prefix=${placeholder "out"} --target ${stdenv.hostPlatform.rust.rustcTarget}
    runHook postInstall
  '';

  checkPhase = ''
    runHook preCheck
    ${buildPackages.rust.envVars.setEnv} cargo ctest -j $NIX_BUILD_CORES --release --frozen --prefix=${placeholder "out"} --target ${stdenv.hostPlatform.rust.rustcTarget}
    runHook postCheck
  '';

  passthru.updateScript = nix-update-script {
    extraArgs = [
      "--version-regex"
      "^libdovi-(.*)$"
    ];
  };

  meta = {
    description = "C library for Dolby Vision metadata parsing and writing";
    homepage = "https://github.com/quietvoid/dovi_tool/tree/main/dolby_vision";
    changelog = "https://github.com/quietvoid/dovi_tool/blob/libdovi-${finalAttrs.version}/dolby_vision/CHANGELOG.md";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ plamper ];
  };
})
