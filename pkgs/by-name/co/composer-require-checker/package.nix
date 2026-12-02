{
  lib,
  fetchgit,
  php,
  versionCheckHook,
}:

php.buildComposerProject2 (finalAttrs: {
  pname = "composer-require-checker";
  version = "4.25.0";

  # Upstream no longer provides the composer.lock in their release artifact
  src = fetchgit {
    url = "https://github.com/maglnet/ComposerRequireChecker";
    tag = finalAttrs.version;
    hash = "sha256-ZZYp/bRsRT87+terJu9N/I4kFT/mvFzP5MwdC46+tqc=";
  };

  vendorHash = "sha256-3iTQIPcd7DGLXWGJdBF51pM3Im8aWiHGcY6U0PMRa8o=";

  doInstallCheck = true;
  nativeInstallCheckInputs = [ versionCheckHook ];

  meta = {
    description = "CLI tool to check whether a specific composer package uses imported symbols that aren't part of its direct composer dependencies";
    homepage = "https://github.com/maglnet/ComposerRequireChecker/";
    changelog = "https://github.com/maglnet/ComposerRequireChecker/releases/tag/${finalAttrs.version}";
    license = lib.licenses.mit;
    mainProgram = "composer-require-checker";
    maintainers = [ lib.maintainers.patka ];
  };
})
