{
  rke2Version = "1.36.7+rke2r1";
  rke2Commit = "da9a5622ed79eb349e0af094a3016ed718e56cc5";
  rke2TarballHash = "sha256-KeN5mrxrDYuoGTw1jpal4umCf1+1NCJtCYXjBQ9d5LI=";
  rke2VendorHash = "sha256-EnSjU4h1USv5cVMdii/3KfGNpCi9eMwcpA09Gt2Ux4s=";
  k8sImageTag = "v1.36.7-rke2r1-build20261125";
  etcdVersion = "v3.6.14-k3s3-build20261127";
  pauseVersion = "3.10.2";
  ccmVersion = "v1.36-r2-build20261130";
  dockerizedVersion = "v1.36.7-rke2r1";
  helmJobVersion = "v0.14.0-build20261117";
  imagesVersions = with builtins; fromJSON (readFile ./images-versions.json);
}
