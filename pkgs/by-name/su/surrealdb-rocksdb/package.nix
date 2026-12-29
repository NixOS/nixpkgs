{
  rocksdb,
  fetchFromGitHub,
  ...
}@args:

(rocksdb.override (builtins.removeAttrs args [ "rocksdb" ])).overrideAttrs rec {
  pname = "rocksdb";
  version = "11.0.0-4-unstable-2026-04-27";
  src = fetchFromGitHub {
    owner = "surrealdb";
    repo = pname;
    rev = "c61f6b921d6f1db0bfa1d6f5490f942ebd8ee286";
    hash = "sha256-SINfQtDNnqaDNnvBosqJsB3PcwUqMv4Zeay0zLJjbGg=";
  };
}
