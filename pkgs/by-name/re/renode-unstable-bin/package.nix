{
  fetchurl,
  renode-bin,
}:

renode-bin.overrideAttrs (
  finalAttrs: _: {
    pname = "renode-unstable";
    version = "1.17.1+20261130git7999bc117";

    src = fetchurl {
      url = "https://builds.renode.io/renode-${finalAttrs.version}.linux.tar.gz";
      hash = "sha256-h4w2gJtFLgfX9MVf4uGZBtX13sW0eqOHbYlc/pYCHag=";
    };

    passthru.updateScript = ./update.sh;
  }
)
