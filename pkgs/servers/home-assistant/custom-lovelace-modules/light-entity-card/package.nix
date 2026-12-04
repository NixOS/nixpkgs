{
  lib,
  buildNpmPackage,
  fetchFromGitHub,
}:

buildNpmPackage (finalAttrs: {
  pname = "light-entity-card";
  version = "7.0.0";

  src = fetchFromGitHub {
    owner = "ljmerza";
    repo = "light-entity-card";
    tag = "v${finalAttrs.version}";
    hash = "sha256-pyQLSxsOGBLvfwTksWuGimGzjFz4Kl+3HnIIseYO5Hs=";
  };

  npmDepsHash = "sha256-pOlNe8coQcIN4rimglLj0tqDNzNyVbsGW2+oUMtql5I=";

  installPhase = ''
    runHook preInstall

    mkdir $out
    cp -v dist/light-entity-card.js* $out/

    runHook postInstall
  '';

  passthru.entrypoint = "light-entity-card.js";

  meta = {
    description = "Control any light or switch entity";
    homepage = "https://github.com/ljmerza/light-entity-card";
    changelog = "https://github.com/ljmerza/light-entity-card/releases/tag/${finalAttrs.src.tag}";
    maintainers = with lib.maintainers; [ SuperSandro2000 ];
    license = lib.licenses.mit;
  };
})
