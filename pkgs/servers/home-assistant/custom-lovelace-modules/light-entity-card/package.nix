{
  lib,
  buildNpmPackage,
  fetchFromGitHub,
}:

buildNpmPackage (finalAttrs: {
  pname = "light-entity-card";
  version = "7.0.1";

  src = fetchFromGitHub {
    owner = "ljmerza";
    repo = "light-entity-card";
    tag = "v${finalAttrs.version}";
    hash = "sha256-rX5puoKi0FD6b8bi0F1SVuZvQCgNfBw0gzDlXwMtz88=";
  };

  npmDepsHash = "sha256-xpuqpjPcD7S8gjEB1KTEn12hHVGSgPSX8bAK200mE0s=";

  installPhase = ''
    runHook preInstall

    mkdir $out
    cp -v dist/light-entity-card.js* $out/

    runHook postInstall
  '';

  passthru.entrypoints = [ "light-entity-card.js" ];

  meta = {
    description = "Control any light or switch entity";
    homepage = "https://github.com/ljmerza/light-entity-card";
    changelog = "https://github.com/ljmerza/light-entity-card/releases/tag/${finalAttrs.src.tag}";
    maintainers = with lib.maintainers; [ SuperSandro2000 ];
    license = lib.licenses.mit;
  };
})
