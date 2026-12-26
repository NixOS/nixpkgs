{
  lib,
  fetchFromGitHub,
  php,
}:

php.buildComposerProject2 (finalAttrs: {
  pname = "pest";
  version = "5.4.0";

  src = fetchFromGitHub {
    owner = "pestphp";
    repo = "pest";
    tag = "v${finalAttrs.version}";
    hash = "sha256-uh7xaqA7pNCJQnILSADRI6nLSbB2QdPBwD5tm0mJZ9M=";
  };

  composerLock = ./composer.lock;
  vendorHash = "sha256-CLcRxkbIotCBGx0vVaSE/eYaVlg1xiXFSnPGvyrRTYM=";

  meta = {
    changelog = "https://github.com/pestphp/pest/releases/tag/v${finalAttrs.version}";
    description = "PHP testing framework";
    homepage = "https://pestphp.com";
    license = lib.licenses.mit;
    mainProgram = "pest";
    maintainers = [ lib.maintainers.patka ];
  };
})
