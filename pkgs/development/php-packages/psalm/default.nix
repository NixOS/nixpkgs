{
  lib,
  fetchurl,
  fetchFromGitHub,
  php,
  versionCheckHook,
  runCommand,
  nix-update-script,
}:

php.buildComposerProject2 (finalAttrs: {
  pname = "psalm";
  version = "7.32.0";

  src = fetchFromGitHub {
    owner = "vimeo";
    repo = "psalm";
    tag = finalAttrs.version;
    hash = "sha256-1yq+Bg1oySTRQ3kVAAl4U8bqe2Qu7Zztseyf8r8NTzY=";
  };

  composerLock = runCommand "composer.lock" { } ''
    ${lib.getExe php} -r '$phar = new Phar("${finalAttrs.passthru.psalm-phar}"); $phar->extractTo(".", "composer.lock");'
    cp composer.lock $out
  '';
  vendorHash = "sha256-eViyvIXkFCH3vZXDKSuWOqa6TKPcFoZfqockuTBw4Lg=";

  doInstallCheck = true;
  nativeInstallCheckInputs = [ versionCheckHook ];

  passthru = {
    # The PHAR file is only required to get the `composer.lock` file
    psalm-phar = fetchurl {
      url = "https://github.com/vimeo/psalm/releases/download/${finalAttrs.version}/psalm.phar";
      hash = "sha256-mxC0KtSwD2vvxynzUVkkB6EHsfT3q12952V0W9Cc80c=";
    };
    updateScript = nix-update-script {
      extraArgs = [
        "--subpackage=psalm-phar"
        # nix-update looks up the hash position of a fetchurl in fetchurl itself
        "--override-filename=pkgs/development/php-packages/psalm/default.nix"
      ];
    };
  };

  meta = {
    changelog = "https://github.com/vimeo/psalm/releases/tag/${finalAttrs.version}";
    description = "Static analysis tool for finding errors in PHP applications";
    homepage = "https://github.com/vimeo/psalm";
    license = lib.licenses.mit;
    mainProgram = "psalm";
    maintainers = with lib.maintainers; [ piotrkwiecinski ];
  };
})
