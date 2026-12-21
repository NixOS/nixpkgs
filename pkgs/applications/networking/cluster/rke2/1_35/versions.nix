{
  rke2Version = "1.35.11+rke2r1";
  rke2Commit = "4039ff3c65203145ba75efebddbbbb2149eaba8c";
  rke2TarballHash = "sha256-cvb+cx1tQuOU1VsCUOiO9KQEet4pw2NcUitFlmrTz14=";
  rke2VendorHash = "sha256-H34lZD6FTaKMjhzWG40u9TrHFCY2RgoqnG7gxaxZBpc=";
  k8sImageTag = "v1.35.11-rke2r1-build20261125";
  etcdVersion = "v3.6.14-k3s3-build20261127";
  pauseVersion = "3.10.2";
  ccmVersion = "v1.35-r2-build20261130";
  dockerizedVersion = "v1.35.11-rke2r1";
  helmJobVersion = "v0.14.0-build20261117";
  imagesVersions = with builtins; fromJSON (readFile ./images-versions.json);
}
