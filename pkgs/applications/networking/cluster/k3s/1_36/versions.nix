{
  k3sVersion = "1.36.8+k3s1";
  k3sCommit = "2c13f9f24824bc4d900a9e7f62348f7634b769f1";
  k3sRepoSha256 = "0d1agikpy9j6w7vjvjq8h68c97ghyn6c0s3ybb4y6j39b07hplzj";
  k3sVendorHash = "sha256-uo0PZUe4YLsXAhovjxRniy0fUoUe7BVDonS1EOlxGgQ=";
  chartVersions = import ./chart-versions.nix;
  imagesVersions = builtins.fromJSON (builtins.readFile ./images-versions.json);
  k3sRootVersion = "0.15.5";
  k3sRootSha256 = "19l3w08ri2mzpv745pmg5blgry52g9gx5qa48mhm03v2al3w9cfk";
  k3sCNIVersion = "1.9.1-k3s1";
  k3sCNISha256 = "1ggaz0p1c2k94car9d89a05smz3zx32sxn197b1l5kmjcnzdwadh";
  containerdVersion = "2.3.8-k3s1.36";
  containerdSha256 = "0cgmaycwrg1l6hnf0mk7p6j3kk9g7fdzg0y20aggc0cd9gwzbaz0";
  containerdPackage = "github.com/k3s-io/containerd/v2";
  criCtlVersion = "1.36.0-k3s1";
  flannelVersion = "v0.28.11";
  flannelPluginVersion = "v1.9.0-flannel1";
  kubeRouterVersion = "v2.12.1-k3s1";
  criDockerdVersion = "v0.3.19-k3s5";
  helmJobVersion = "v0.14.2-build20261207";
}
