{
  stdenv,
  lib,
  fetchFromGitHub,
  fetchYarnDeps,
  yarnConfigHook,
  yarnBuildHook,
  yarnInstallHook,
  nodejs,
  nix-update-script,
}:
stdenv.mkDerivation (finalAttrs: {
  pname = "spellchecker-cli";
  version = "7.0.7";

  strictDeps = true;
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "tbroadley";
    repo = "spellchecker-cli";
    tag = "v${finalAttrs.version}";
    hash = "sha256-iC9W7eQno0sGrN49tOt9/MsxJ04gGU6Ri+jJejjqcQc=";
  };

  yarnOfflineCache = fetchYarnDeps {
    yarnLock = finalAttrs.src + "/yarn.lock";
    hash = "sha256-8ODAyW4NRoBk3JCb/ZEQ6MnfVqpoDnroXfwo4vbPeqA=";
  };

  nativeBuildInputs = [
    yarnConfigHook
    yarnBuildHook
    yarnInstallHook
    nodejs
  ];

  yarnBuildScript = "prepack";

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "A command-line tool for spellchecking files";
    homepage = "https://www.npmjs.com/package/spellchecker-cli";
    mainProgram = "spellchecker";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ WiredMic ];
  };
})
