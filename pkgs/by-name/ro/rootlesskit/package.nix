{
  lib,
  buildGoModule,
  fetchFromGitHub,
  nix-update-script,
  nixosTests,
}:

buildGoModule (finalAttrs: {
  pname = "rootlesskit";
  version = "3.4.0";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "rootless-containers";
    repo = "rootlesskit";
    rev = "v${finalAttrs.version}";
    hash = "sha256-YOVUj5XuZrkNnCub223bafa873sXrz7wfHvgBOUMvJ8=";
  };

  vendorHash = "sha256-IY9dj0juFfTXmi+01RY3G+WXi5cO/idcdvSUmWAJ/kY=";

  checkFlags = [
    "-skip=TestSourceIPTransparentBackend/iptables"
  ];

  passthru = {
    updateScript = nix-update-script { };
    tests = nixosTests.docker-rootless;
  };

  meta = {
    homepage = "https://github.com/rootless-containers/rootlesskit";
    description = ''Kind of Linux-native "fake root" utility, made for mainly running Docker and Kubernetes as an unprivileged user'';
    license = lib.licenses.asl20;
    maintainers = [ ];
    platforms = lib.platforms.linux;
  };
})
