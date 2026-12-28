{
  rke2Version = "1.37.4+rke2r1";
  rke2Commit = "d541d07b1bde3a3191a4d1241263deb397765c4c";
  rke2TarballHash = "sha256-2oJVIgxuqjb8iWQeDIHiwdrwAjL5U4oTKJ9dz/wYgqA=";
  rke2VendorHash = "sha256-HUioYK9DzvvvxImajesaigFo8iebDNyzRLtNZZWC52E=";
  k8sImageTag = "v1.37.4-rke2r1-build20261209";
  etcdVersion = "v3.7.4-k3s1-build20261210";
  pauseVersion = "3.10.2";
  ccmVersion = "v1.37-r3-build20261210";
  dockerizedVersion = "v1.37.4-rke2r1";
  helmJobVersion = "v0.14.2-build20261207";
  imagesVersions = with builtins; fromJSON (readFile ./images-versions.json);
}
