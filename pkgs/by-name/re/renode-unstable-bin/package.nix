{
  fetchurl,
  renode-bin,
}:

renode-bin.overrideAttrs (
  finalAttrs: _: {
    pname = "renode-unstable";
    version = "1.17.1+20261221git6099fb8ac";

    src = fetchurl {
      url = "https://builds.renode.io/renode-${finalAttrs.version}.linux.tar.gz";
      hash = "sha256-bLCZ8x0pDvG7UjEw1p+XAUh7mR5QA+lCxgQ3Q63rZOo=";
    };

    passthru.updateScript = ./update.sh;
  }
)
