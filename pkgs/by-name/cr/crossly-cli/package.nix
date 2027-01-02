{
  lib,
  buildNpmPackage,
  fetchFromGitHub,
  nodejs,
  versionCheckHook,
}:

buildNpmPackage (finalAttrs: {
  __structuredAttrs = true;

  pname = "crossly-cli";
  version = "0.3.2";

  src = fetchFromGitHub {
    owner = "crossly-dev";
    repo = "crossly-cli";
    tag = "@crossly/cli@${finalAttrs.version}";
    hash = "sha256-T/vQnhV5P0aOFfENHiG6xVrMQnBs+ulnrWt2/Q3yEQY=";
  };

  sourceRoot = "${finalAttrs.src.name}/seller";

  # Upstream does not ship a lock file for the npm package
  postPatch = ''
    cp ${./package-lock.json} package-lock.json
  '';

  npmDepsHash = "sha256-+iA2YhYlTvDTZTultvAk31C5My2Fdv3cGgLw3iMg/no=";

  doInstallCheck = true;
  nativeInstallCheckInputs = [ versionCheckHook ];
  versionCheckProgramArg = "--version";

  meta = {
    description = "Command-line client for the Crossly crosslisting API";
    homepage = "https://crossly.net";
    changelog = "https://github.com/crossly-dev/crossly-cli/blob/${finalAttrs.src.tag}/seller/CHANGELOG.md";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ crosslyethan ];
    mainProgram = "crossly";
    inherit (nodejs.meta) platforms;
  };
})
