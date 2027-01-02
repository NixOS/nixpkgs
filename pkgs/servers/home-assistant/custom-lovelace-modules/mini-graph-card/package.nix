{
  lib,
  buildNpmPackage,
  fetchFromGitHub,
}:

buildNpmPackage rec {
  pname = "mini-graph-card";
  version = "0.14.1";

  src = fetchFromGitHub {
    owner = "kalkih";
    repo = "mini-graph-card";
    tag = "v${version}";
    hash = "sha256-EULcF7qBZxTnlV7suFFpeQn+ZJfOKpOIlbKN0fysRzo=";
  };

  npmDepsHash = "sha256-IUUSsmX7/NEuc0lD0OgkblgXaSBOrVjpt8nY41n1GcI=";

  installPhase = ''
    runHook preInstall

    mkdir $out
    cp -v dist/mini-graph-card-bundle.js $out/

    runHook postInstall
  '';

  passthru.entrypoints = [ "mini-graph-card-bundle.js" ];

  meta = {
    changelog = "https://github.com/kalkih/mini-graph-card/releases/tag/v${version}";
    description = "Minimalistic graph card for Home Assistant Lovelace UI";
    homepage = "https://github.com/kalkih/mini-graph-card";
    maintainers = with lib.maintainers; [ hexa ];
    license = lib.licenses.mit;
  };
}
