rec {
  version = "0.20.0-dev.2";
  tag = version;
  hash = "sha256-BdqS2FG5gPD9C45KVjDGECVKV8VQ20qQgYYd8T3w2Jg=";
  cargoHash = "sha256-IEQ/GGMtBzWgxalgIGOszybn8Yt96I5CwRjPPo9H0fU=";
  updateScript = ./update-unstable.sh;
  patches = [ ./0001-no-network-test.patch ];
  postPatch = ''
    rm tests/fetch.ua
  '';
}
