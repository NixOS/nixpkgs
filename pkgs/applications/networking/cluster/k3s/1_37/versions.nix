{
  k3sVersion = "1.37.4+k3s1";
  k3sCommit = "7543011913203918f19d4049d8cc58ab42d67605";
  k3sRepoSha256 = "0dp9niaik3frgz0ngf5jaw00zgayidvh2x2akf3v451fr3mqp6js";
  k3sVendorHash = "sha256-uTDkXS60mv0GL8Y+wa6YPqLrokS40/OJVckQUgdXnSA=";
  chartVersions = import ./chart-versions.nix;
  imagesVersions = builtins.fromJSON (builtins.readFile ./images-versions.json);
  k3sRootVersion = "0.15.5";
  k3sRootSha256 = "19l3w08ri2mzpv745pmg5blgry52g9gx5qa48mhm03v2al3w9cfk";
  k3sCNIVersion = "1.9.1-k3s1";
  k3sCNISha256 = "1ggaz0p1c2k94car9d89a05smz3zx32sxn197b1l5kmjcnzdwadh";
  containerdVersion = "2.3.8-k3s1";
  containerdSha256 = "1rfw277d5636djh8272dn8d1i3rvsdwdvl4yfjfyacfgxpk8n88q";
  containerdPackage = "github.com/k3s-io/containerd/v2";
  criCtlVersion = "1.37.0-k3s1";
  flannelVersion = "v0.28.11";
  flannelPluginVersion = "v1.9.0-flannel1";
  kubeRouterVersion = "v2.12.1-k3s1";
  criDockerdVersion = "v0.3.19-k3s5";
  helmJobVersion = "v0.14.2-build20261207";
}
