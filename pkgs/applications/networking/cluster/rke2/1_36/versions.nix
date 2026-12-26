{
  rke2Version = "1.36.8+rke2r1";
  rke2Commit = "4a4e41249cbaa3a80cf8cf656cd3f09efec7dda3";
  rke2TarballHash = "sha256-PGspAkMbCw8jlMS+ezUsHloSG2jTnfz2K53tEse7fSM=";
  rke2VendorHash = "sha256-ked5LlKCPTPGSSN0Q/94KZIJy+jJYPizAzKWRLshCME=";
  k8sImageTag = "v1.36.8-rke2r1-build20261209";
  etcdVersion = "v3.6.17-k3s1-build20261210";
  pauseVersion = "3.10.2";
  ccmVersion = "v1.36-r3-build20261210";
  dockerizedVersion = "v1.36.8-rke2r1";
  helmJobVersion = "v0.14.2-build20261207";
  imagesVersions = with builtins; fromJSON (readFile ./images-versions.json);
}
