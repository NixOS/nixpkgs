{
  php,
  fetchFromGitHub,
  lib,
}:

php.buildComposerProject2 (finalAttrs: {
  pname = "hmr_enabler";
  # composer doesn't support our unstable version format
  # version = "1.5.0-dev.0-unstable-2026-08-26";
  version = "0";

  src = fetchFromGitHub {
    owner = "nextcloud";
    repo = "hmr_enabler";
    rev = "fe035a3c57936adb4b14d6c20ac3b42bfae303a8";
    hash = "sha256-J43/ZWO++3oQt7o4CIgvUGtsi1823Ml7ZmwloWQifNA=";
  };

  composerNoDev = false;
  vendorHash = "sha256-Mr8YtYx/+hYVfjfVWPgdB4ymfDlGyRG6b8iJiSAeoI4=";

  postInstall = ''
    chmod -R u+w $out/share
    mv $out/share/php/hmr_enabler/* $out/
    rm -r $out/share $out/composer.* $out/Makefile $out/psalm.xml $out/tests
  '';

  meta = {
    description = "Development Nextcloud app to enable apps to use hot module reloading";
    homepage = "https://github.com/nextcloud/hmr_enabler";
    changelog = "https://github.com/nextcloud/hmr_enabler/blob/master/CHANGELOG.md";
    license = lib.licenses.agpl3Plus;
    maintainers = with lib.maintainers; [ onny ];
  };

})
