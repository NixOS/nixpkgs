{
  k3sVersion = "1.35.12+k3s1";
  k3sCommit = "45ade48cec60cae78c6a8c52670e0ca987e0afa5";
  k3sRepoSha256 = "1yb1nljc2hpg4vxb60zjjm15ypnh4vl5fq26gi8j9z6y4lbigm7q";
  k3sVendorHash = "sha256-B0LVVugXXs3TDQiBbCbe2Vuvnw36Xwse6d1yesck248=";
  chartVersions = import ./chart-versions.nix;
  imagesVersions = builtins.fromJSON (builtins.readFile ./images-versions.json);
  k3sRootVersion = "0.15.5";
  k3sRootSha256 = "19l3w08ri2mzpv745pmg5blgry52g9gx5qa48mhm03v2al3w9cfk";
  k3sCNIVersion = "1.9.1-k3s1";
  k3sCNISha256 = "1ggaz0p1c2k94car9d89a05smz3zx32sxn197b1l5kmjcnzdwadh";
  containerdVersion = "2.2.10-k3s1";
  containerdSha256 = "03dilymayij81zl6il9hibhyfm56xlx0sxdqjy1r1lanyi6p85yc";
  containerdPackage = "github.com/k3s-io/containerd/v2";
  criCtlVersion = "1.35.0-k3s2";
  flannelVersion = "v0.28.11";
  flannelPluginVersion = "v1.9.0-flannel1";
  kubeRouterVersion = "v2.12.1-k3s1";
  criDockerdVersion = "v0.3.19-k3s3";
  helmJobVersion = "v0.14.2-build20261207";
}
