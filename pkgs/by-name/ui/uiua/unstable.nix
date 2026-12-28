rec {
  version = "0.20.0-dev.3";
  tag = version;
  hash = "sha256-D/Sq2kREuLBjHAjhwP6g6s58tbgd0lyvGMdRp5aPIVo=";
  cargoHash = "sha256-QylEg9PM/z3LAhABhNV++B4s5jm+SM7iT7V+rAUQ5UY=";
  updateScript = ./update-unstable.sh;
  patches = [ ./0001-no-network-test.patch ];
  postPatch = ''
    rm tests/fetch.ua
  '';
}
