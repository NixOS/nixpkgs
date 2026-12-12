{
  lib,
  buildNpmPackage,
  fetchFromGitHub,
  gitUpdater,
}:

buildNpmPackage (finalAttrs: {
  pname = "seriesoftubes";
  version = "5.13.1";
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "fjaeckel";
    repo = "seriesoftubes";
    tag = "v${finalAttrs.version}";
    hash = "sha256-Cj8LbST00q7nNE5mv7nU8TaiaiRFYc28lZkQIWMXHUA=";
  };

  npmDepsHash = "sha256-zQWwnfDi8J/7jnlQBi0Nli8V3sGAYu8XlAwP7eX0SU8=";

  installPhase = ''
    runHook preInstall

    mkdir -p $out/share/seriesoftubes
    cp -r _site/. $out/share/seriesoftubes/

    runHook postInstall
  '';

  passthru.updateScript = gitUpdater { };

  meta = {
    description = ''
      Cartoon browser game about how the internet really works:
      lay fiber and subsea cables, peer at IXPs, bill on the 95th percentile
      and survive backhoes, sharks and route leaks on your way to Tier 1
    '';
    homepage = "https://seriesoftub.es/";
    changelog = "https://github.com/fjaeckel/seriesoftubes/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ felbinger ];
  };
})
