{
  lib,
  buildGoModule,
  fetchFromGitHub,
}:

buildGoModule (finalAttrs: {
  pname = "bazel-buildtools";
  version = "10.3.0";

  src = fetchFromGitHub {
    owner = "bazel-contrib";
    repo = "buildtools";
    rev = "v${finalAttrs.version}";
    hash = "sha256-N+iRkuHmH507d1D0/QE1XFQqvL2143puwSmRtuR6pRU=";
  };

  vendorHash = "sha256-07QMfTOFtvoHojlHg/zDONcjfHefYAzGxklXPxbjwGE=";

  preBuild = ''
    rm -r warn/docs
  '';

  proxyVendor = true;

  doCheck = false;

  excludedPackages = [ "generatetables" ];

  ldflags = [
    "-s"
    "-w"
    "-X main.buildVersion=${finalAttrs.version}"
    "-X main.buildScmRevision=${finalAttrs.src.rev}"
  ];

  __structuredAttrs = true;

  meta = {
    description = "Tools for working with Google's bazel buildtool. Includes buildifier, buildozer, and unused_deps";
    homepage = "https://github.com/bazel-contrib/buildtools";
    changelog = "https://github.com/bazel-contrib/buildtools/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.asl20;
    teams = [ lib.teams.bazel ];
  };
})
