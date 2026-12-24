{
  rke2Version = "1.37.3+rke2r1";
  rke2Commit = "ae30c8d880495cf26dc844a9091dac7bed1bbf45";
  rke2TarballHash = "sha256-h6W0Z3Pm/TV4eVsxmakQ3d2G7iNf5VARa3X2cmF3EVs=";
  rke2VendorHash = "sha256-BBiuM/2K/1eibO0JsK6xPQCfItA9Xi/60tqUufNmE6s=";
  k8sImageTag = "v1.37.3-rke2r1-build20261125";
  etcdVersion = "v3.7.1-k3s3-build20261126";
  pauseVersion = "3.10.2";
  ccmVersion = "v1.37-r2-build20261130";
  dockerizedVersion = "v1.37.3-rke2r1";
  helmJobVersion = "v0.14.0-build20261117";
  imagesVersions = with builtins; fromJSON (readFile ./images-versions.json);
}
