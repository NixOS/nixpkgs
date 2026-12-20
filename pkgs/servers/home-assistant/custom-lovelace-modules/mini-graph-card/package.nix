{
  lib,
  buildNpmPackage,
  fetchFromGitHub,
}:

buildNpmPackage rec {
  pname = "mini-graph-card";
  version = "0.14.0-dev.4";

  src = fetchFromGitHub {
    owner = "kalkih";
    repo = "mini-graph-card";
    tag = "v${version}";
    hash = "sha256-2SCrDCNXzpaCSMz9KO8i9XlOWO0ffY+6eQ3VSHKzrl8=";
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
