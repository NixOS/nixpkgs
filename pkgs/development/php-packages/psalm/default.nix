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
  version = "7.62.0";

  src = fetchFromGitHub {
    owner = "vimeo";
    repo = "psalm";
    tag = finalAttrs.version;
    hash = "sha256-dHaCCscpX2A3NYbReI7STjew0n8juAVqf1n5zjHZD14=";
  };

  composerLock = runCommand "composer.lock" { } ''
    ${lib.getExe php} -r '$phar = new Phar("${finalAttrs.passthru.psalm-phar}"); $phar->extractTo(".", "composer.lock");'
    cp composer.lock $out
  '';
  vendorHash = "sha256-bQHWH1uPYwopg+Yg/kYdiYLWX3Do1Taj9IDGKkBBiBY=";

  doInstallCheck = true;
  nativeInstallCheckInputs = [ versionCheckHook ];

  passthru = {
    # The PHAR file is only required to get the `composer.lock` file
    psalm-phar = fetchurl {
      url = "https://github.com/vimeo/psalm/releases/download/${finalAttrs.version}/psalm.phar";
      hash = "sha256-Tf4pDhMWKbn0jqaEreby+6gFfBLlTCYitQgEn7cylz4=";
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
