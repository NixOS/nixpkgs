{
  k3sVersion = "1.35.11+k3s1";
  k3sCommit = "131e6d9a0cfebfa9824f44878737e02890b9f5de";
  k3sRepoSha256 = "0m837l4px6bvw6i0h82bza7dywhkxb57vfwm4gacm6dm6qwq6vm9";
  k3sVendorHash = "sha256-S43FYcy5Oy1BjmJdxYqVoXgdxi9sw1y5db5WnHnMAo4=";
  chartVersions = import ./chart-versions.nix;
  imagesVersions = builtins.fromJSON (builtins.readFile ./images-versions.json);
  k3sRootVersion = "0.15.4";
  k3sRootSha256 = "0hdw1yxxz54j29d20glfzndl6sslrzkmh31ykq8w8cpzpzqh93n2";
  k3sCNIVersion = "1.9.1-k3s1";
  k3sCNISha256 = "1ggaz0p1c2k94car9d89a05smz3zx32sxn197b1l5kmjcnzdwadh";
  containerdVersion = "2.2.10-k3s1";
  containerdSha256 = "03dilymayij81zl6il9hibhyfm56xlx0sxdqjy1r1lanyi6p85yc";
  containerdPackage = "github.com/k3s-io/containerd/v2";
  criCtlVersion = "1.35.0-k3s2";
  flannelVersion = "v0.28.11";
  flannelPluginVersion = "v1.9.0-flannel1";
  kubeRouterVersion = "v2.11.1-k3s2";
  criDockerdVersion = "v0.3.19-k3s3";
  helmJobVersion = "v0.14.0-build20261106";
}
