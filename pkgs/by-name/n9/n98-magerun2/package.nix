{
  lib,
  cacert,
  fetchFromGitHub,
  php,
  versionCheckHook,
}:

php.buildComposerProject2 (finalAttrs: {
  pname = "n98-magerun2";
  version = "10.2.0";

  src = fetchFromGitHub {
    owner = "netz98";
    repo = "n98-magerun2";
    tag = finalAttrs.version;
    hash = "sha256-hjNMzqA7WAc12nD4xzyFGVu+h+SOXObh8hmsPUknE2g=";
  };

  vendorHash = "sha256-vZZO6fVBgYcRBDPIC5zJ2vwKpeQ7ULzPP1Hil0nWiDA=";

  postInstall = ''
    rm $out/share/php/n98-magerun2/vendor/rmccue/requests/certificates/cacert.pem
    ln -s ${cacert}/etc/ssl/certs/ca-bundle.crt $out/share/php/n98-magerun2/vendor/rmccue/requests/certificates/cacert.pem
  '';

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;

  meta = {
    changelog = "https://magerun.net/category/magerun/";
    description = "Swiss army knife for Magento2 developers";
    homepage = "https://magerun.net/";
    license = lib.licenses.mit;
    mainProgram = "n98-magerun2";
    teams = [ lib.teams.php ];
  };
})
