{
  rke2Version = "1.35.12+rke2r1";
  rke2Commit = "bebfe41adaad39b0b0d1ceb3a7a8a7779a959d32";
  rke2TarballHash = "sha256-H3SBHUnIIXKHXqYXXuYJeQDWuSVs5tRWoy/l8LQ9JR8=";
  rke2VendorHash = "sha256-SSozXifHVWzwflpTGrWXEvsZOKcy1SOjqPykB9qlhOk=";
  k8sImageTag = "v1.35.12-rke2r1-build20261209";
  etcdVersion = "v3.6.17-k3s1-build20261210";
  pauseVersion = "3.10.2";
  ccmVersion = "v1.35-r3-build20261210";
  dockerizedVersion = "v1.35.12-rke2r1";
  helmJobVersion = "v0.14.2-build20261207";
  imagesVersions = with builtins; fromJSON (readFile ./images-versions.json);
}
