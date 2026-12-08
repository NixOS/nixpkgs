{
  lib,
  stdenvNoCC,
  fetchFromGitHub,
  nix-update-script,
  nixosTests,
}:

stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "wallos";
  version = "6.0.1";

  src = fetchFromGitHub {
    owner = "ellite";
    repo = "Wallos";
    rev = "v${finalAttrs.version}";
    hash = "sha256-Fpg9vVb+CJ6tW5a1ohNh3TpJlzhe3krEPY2e3C7WC/Y=";
  };

  strictDeps = true;
  __structuredAttrs = true;

  dontBuild = true;

  installPhase = ''
    runHook preInstall

    mkdir -p $out/share/php/wallos
    cp -r \
      api db endpoints includes libs migrations \
      images scripts styles webfonts \
      *.php robots.txt service-worker.js \
      LICENSE.md README.md \
      $out/share/php/wallos

    # bind targets
    mkdir -p $out/share/php/wallos/.tmp
    mkdir -p $out/share/php/wallos/images/uploads/logos

    runHook postInstall
  '';

  passthru.updateScript = nix-update-script { };

  passthru.tests.wallos = nixosTests.wallos;

  meta = {
    description = "Self-hosted personal subscription tracker";
    homepage = "https://github.com/ellite/Wallos";
    changelog = "https://github.com/ellite/Wallos/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.gpl3Only;
    maintainers = with lib.maintainers; [ trbn1 ];
    platforms = lib.platforms.all;
  };
})
