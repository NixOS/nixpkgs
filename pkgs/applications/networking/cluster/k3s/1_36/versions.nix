{
  k3sVersion = "1.36.7+k3s1";
  k3sCommit = "d20a2d79cff642dac3cf3639c768944f95f4d106";
  k3sRepoSha256 = "04n1gvpadj0vfpxrrq035rzvbjk65xz1bcha9mp4pr58m0xy1jvh";
  k3sVendorHash = "sha256-xA+q+4LhqQsXjm+408b+FathDDOOR3eLgh/BIkA5mjw=";
  chartVersions = import ./chart-versions.nix;
  imagesVersions = builtins.fromJSON (builtins.readFile ./images-versions.json);
  k3sRootVersion = "0.15.4";
  k3sRootSha256 = "0hdw1yxxz54j29d20glfzndl6sslrzkmh31ykq8w8cpzpzqh93n2";
  k3sCNIVersion = "1.9.1-k3s1";
  k3sCNISha256 = "1ggaz0p1c2k94car9d89a05smz3zx32sxn197b1l5kmjcnzdwadh";
  containerdVersion = "2.3.7-k3s1.36";
  containerdSha256 = "0y1bcf9wij1ps4n98l0ydpdh4lxrdabmcwwkbis6gvp45v1kaar2";
  containerdPackage = "github.com/k3s-io/containerd/v2";
  criCtlVersion = "1.36.0-k3s1";
  flannelVersion = "v0.28.11";
  flannelPluginVersion = "v1.9.0-flannel1";
  kubeRouterVersion = "v2.11.1-k3s1";
  criDockerdVersion = "v0.3.19-k3s5";
  helmJobVersion = "v0.14.0-build20261106";
}
