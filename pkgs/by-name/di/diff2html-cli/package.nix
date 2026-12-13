{
  lib,
  stdenv,
  fetchFromGitHub,
  fetchYarnDeps,
  yarnConfigHook,
  yarnBuildHook,
  yarnInstallHook,
  nodejs,
  nix-update-script,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "diff2html-cli";
  version = "6.2.0";

  src = fetchFromGitHub {
    owner = "rtfpessoa";
    repo = "diff2html-cli";
    rev = finalAttrs.version;
    hash = "sha256-wIMXwZ/dtJAkfGEkAWePNBS0f9vLK6jOFtqKRbhOOC4=";
  };

  postPatch = ''
    substituteInPlace package.json \
      --replace-fail "4.2.1" "${finalAttrs.version}";
  '';

  yarnOfflineCache = fetchYarnDeps {
    inherit (finalAttrs) src;
    hash = "sha256-6iF+dSJKlVZiWlqOFU/JdOgO5MtrISugjGdBrgw5oLM=";
  };

  nativeBuildInputs = [
    yarnConfigHook
    yarnBuildHook
    yarnInstallHook
    nodejs
  ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Generate pretty HTML diffs from unified and git diff output in your terminal";
    homepage = "https://diff2html.xyz#cli";
    license = lib.licenses.mit;
    maintainers = [ ];
    mainProgram = "diff2html";
  };
})
