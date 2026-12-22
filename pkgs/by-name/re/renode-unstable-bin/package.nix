{
  fetchurl,
  renode-bin,
}:

renode-bin.overrideAttrs (
  finalAttrs: _: {
    pname = "renode-unstable";
    version = "1.17.1+20261210gita821b3141";

    src = fetchurl {
      url = "https://builds.renode.io/renode-${finalAttrs.version}.linux.tar.gz";
      hash = "sha256-OlC47MzBVp6MSfsf4sRjqytqUzRPnb7Z6ugXHfAOCDQ=";
    };

    passthru.updateScript = ./update.sh;
  }
)
