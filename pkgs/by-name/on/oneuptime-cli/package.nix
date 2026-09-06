{
  lib,
  buildNpmPackage,
  fetchFromGitHub,
  fetchNpmDeps,
  nodejs_26,
  versionCheckHook,
}:

buildNpmPackage (finalAttrs: {
  pname = "oneuptime-cli";
  version = "18.7.6";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "OneUptime";
    repo = "oneuptime";
    tag = finalAttrs.version;
    hash = "sha256-gqjUg10qR8oEMPdtTlbCnl1nY56aNYto5l0kALdFWL8=";
  };

  sourceRoot = "${finalAttrs.src.name}/packages/CLI";

  nodejs = nodejs_26;

  npmDepsHash = "sha256-0fI/aZl+MqvrI07h1fdWWVfGob/S1hpyeCqv0FZ48rU=";

  # unpackPhase only makes sourceRoot writable, and Common sits outside it.
  postPatch = ''
    chmod -R u+w ..
  '';

  # CLI depends on Common as `file:../Common`, so npm symlinks it rather than installing it.
  preBuild = ''
    (
      cd ../Common
      export npmDeps=${
        fetchNpmDeps {
          name = "oneuptime-common-npm-deps-${finalAttrs.version}";
          src = "${finalAttrs.src}/packages/Common";
          hash = "sha256-/2s0V0M3FrIkxNQJMieJOYcbwjT3BGde8AZNKmQJXlk=";
        }
      }
      npmConfigHook
    )
  '';

  # Skip prepack, which rebuilds the bundle.
  npmPackFlags = [ "--ignore-scripts" ];

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;
  versionCheckProgramArg = "version";

  meta = {
    description = "Command-line interface for managing OneUptime resources";
    homepage = "https://github.com/OneUptime/oneuptime";
    changelog = "https://github.com/OneUptime/oneuptime/releases/tag/${finalAttrs.version}";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ kashw2 ];
    mainProgram = "oneuptime";
    platforms = lib.platforms.linux;
  };
})
