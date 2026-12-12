{
  lib,
  stdenvNoCC,
  fetchurl,
  installShellFiles,
  buildPackages,
  withShellCompletions ? stdenvNoCC.hostPlatform.emulatorAvailable buildPackages,
  # tests
  testers,
}:
let
  version = "0.12.316";

  sources = {
    x86_64-linux = {
      url = "https://artifacts.nebius.cloud/cli/release/${version}/linux/x86_64/nebius";
      hash = "sha256-R3heKW+EUb0S+3rZvqknNLwsk9+F+iAaDTQG8z93iGc=";
    };
    aarch64-linux = {
      url = "https://artifacts.nebius.cloud/cli/release/${version}/linux/arm64/nebius";
      hash = "sha256-Rn53CoHlpBR5HxT0mWjcvmR2/CF+fAHJYOUYxjX6gzQ=";
    };
    aarch64-darwin = {
      url = "https://artifacts.nebius.cloud/cli/release/${version}/darwin/arm64/nebius";
      hash = "sha256-RPJ1/ZwuXr15dgB5E6P/hluCqWLy8w8+qLC+TeSsvcw=";
    };
  };
in
stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "nebius";
  inherit version;

  src = fetchurl (
    sources.${stdenvNoCC.hostPlatform.system}
      or (throw "Unsupported system: ${stdenvNoCC.hostPlatform.system}")
  );

  dontUnpack = true;
  dontConfigure = true;
  dontBuild = true;
  dontStrip = true;

  __structuredAttrs = true;
  strictDeps = true;

  nativeBuildInputs = [
    installShellFiles
  ];

  emulator = lib.optionalString (
    withShellCompletions && !stdenvNoCC.buildPlatform.canExecute stdenvNoCC.hostPlatform
  ) (stdenvNoCC.hostPlatform.emulator buildPackages);

  installPhase = ''
    runHook preInstall

    install -Dm755 -- "$src" "$out/bin/nebius"
  ''
  + lib.optionalString withShellCompletions ''
    for shell in bash zsh fish; do
      ''${emulator:+"$emulator"} "$out/bin/nebius" completion "$shell" > "nebius.$shell"
      installShellCompletion "nebius.$shell"
    done
  ''
  + ''
    runHook postInstall
  '';

  passthru = {
    updateScript = ./update.sh;
    tests.version = testers.testVersion {
      package = finalAttrs.finalPackage;
      command = "nebius version";
    };
  };

  meta = {
    description = "Command line interface for Nebius cloud platform";
    homepage = "https://docs.nebius.com/cli";
    changelog = "https://docs.nebius.com/cli/release-notes";
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    license = lib.licenses.unfree;
    maintainers = [ lib.maintainers.taranarmo ];
    platforms = builtins.attrNames sources;
    mainProgram = "nebius";
  };
})
