{
  lib,
  buildPythonPackage,
  fetchPypi,
  flit-core_3,
  feedparser,
  httpx,
  loca,
  markdownify,
  trio,
}:

buildPythonPackage (finalAttrs: {
  pname = "rsskey";
  version = "0.2.0";
  pyproject = true;

  src = fetchPypi {
    inherit (finalAttrs) pname version;
    hash = "sha256-QedLuwd0ES2LWhZ72Cjh3+ZZ7HbRyNsyLN9lNFbY5dQ=";
  };

  build-system = [ flit-core_3 ];

  dependencies = [
    feedparser
    httpx
    loca
    markdownify
    trio
  ];

  doCheck = false; # upstream has no test
  pythonImportsCheck = [ "rsskey" ];

  meta = {
    description = "RSS feed mirror on Misskey";
    homepage = "https://sr.ht/~cnx/rsskey";
    license = lib.licenses.agpl3Plus;
    maintainers = with lib.maintainers; [ McSinyx ];
  };
})
