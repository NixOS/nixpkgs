{
  k3sVersion = "1.37.3+k3s1";
  k3sCommit = "77c474604bef328a4fd421fd5161c9ab3acedf32";
  k3sRepoSha256 = "17x4kbkzlpr4g5wlhj6s9vn1dvjvh50w3vqmhxc73awlp1dm996i";
  k3sVendorHash = "sha256-cRvb55MsKwwT/YYkJ9uMns7kJPgpCitygyOhpEEvuqs=";
  chartVersions = import ./chart-versions.nix;
  imagesVersions = builtins.fromJSON (builtins.readFile ./images-versions.json);
  k3sRootVersion = "0.15.4";
  k3sRootSha256 = "0hdw1yxxz54j29d20glfzndl6sslrzkmh31ykq8w8cpzpzqh93n2";
  k3sCNIVersion = "1.9.1-k3s1";
  k3sCNISha256 = "1ggaz0p1c2k94car9d89a05smz3zx32sxn197b1l5kmjcnzdwadh";
  containerdVersion = "2.3.7-k3s1";
  containerdSha256 = "01iwvbnxk4bs53gyhk0w5c9gc8wc856jksa0dsm73iskb5fs8dci";
  containerdPackage = "github.com/k3s-io/containerd/v2";
  criCtlVersion = "1.37.0-k3s1";
  flannelVersion = "v0.28.11";
  flannelPluginVersion = "v1.9.0-flannel1";
  kubeRouterVersion = "v2.11.1-k3s1";
  criDockerdVersion = "v0.3.19-k3s5";
  helmJobVersion = "v0.14.0-build20261106";
}
