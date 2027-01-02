{
  buildDartApplication,
  fetchFromGitHub,
  lib,
  dartUpdateScript,
  nix-update-script,
}:

buildDartApplication (finalAttrs: {
  doInstallCheck = true;
  installCheckPhase = ''
    runHook preInstallCheck

    [[ "$("$out/bin/unsure" "4~6 * 1~2" | head --lines=2)" == "$(printf '\n\t%s' '5~11')" ]]

    runHook postInstallCheck
  '';
  meta = {
    changelog = "https://github.com/filiph/unsure/blob/${finalAttrs.src.rev}/CHANGELOG.md";
    description = "Calculate with numbers you’re not sure about";
    downloadPage = "https://github.com/filiph/unsure";
    homepage = "https://filiph.github.io/unsure";
    license = lib.licenses.mit;
    mainProgram = "unsure";
    maintainers = [
      lib.maintainers.l0b0
      lib.maintainers.rksm
    ];
  };
  passthru.updateScript = dartUpdateScript {
    updater = nix-update-script {
      extraArgs = [ "--version=branch" ];
    };
  };
  pname = "unsure";
  pubspecLock = lib.importJSON ./pubspec.lock.json;
  src = fetchFromGitHub {
    hash = "sha256-gDzNaYFvulK2Fdz86SWYMxFvD+edHK1MJosFvtVkeNE=";
    owner = "filiph";
    repo = "unsure";
    rev = "9e2da5ef67fd084891e1962185643064e4ca0f8b";
  };
  version = "0.6.0";
})
