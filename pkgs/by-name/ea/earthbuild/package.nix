{
  lib,
  buildGoModule,
  fetchFromGitHub,
  stdenv,
  testers,
}:

buildGoModule (finalAttrs: {
  pname = "earthbuild";
  version = "0.8.20";

  src = fetchFromGitHub {
    owner = "EarthBuild";
    repo = "earthbuild";
    rev = "v${finalAttrs.version}";
    hash = "sha256-wac99bUplPe1bfv3GiJGK+41rYYtPL8DTMeRUiUNokI=";
  };

  vendorHash = "sha256-/CqjHK4ssnnFTdnCncrPI4xC7nm5cchT2DVbI5roAxM=";

  __structuredAttrs = true;
  subPackages = [
    "cmd/earth"
    "cmd/debugger"
  ];

  env.CGO_ENABLED = 0;

  ldflags = [
    "-s"
    "-w"
    "-X main.Version=v${finalAttrs.version}"
    "-X main.DefaultBuildkitdImage=docker.io/earthbuild/buildkitd:v${finalAttrs.version}"
    "-X main.GitSha=v${finalAttrs.version}"
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [
    "-extldflags '-static'"
  ];

  tags = [
    "dfrunmount"
    "dfrunnetwork"
    "dfrunsecurity"
    "dfsecrets"
    "dfssh"
  ];

  postInstall = ''
    mv $out/bin/debugger $out/bin/earth-debugger
    ln -s $out/bin/earth-debugger $out/bin/earthly-debugger
    ln -s $out/bin/earth $out/bin/earthly
  '';

  passthru = {
    tests.version = testers.testVersion {
      package = finalAttrs.finalPackage;
      version = "v${finalAttrs.version}";
    };
  };

  meta = {
    description = "Build automation for the container era";
    mainProgram = "earth";
    homepage = "https://earthbuild.dev/";
    changelog = "https://github.com/EarthBuild/earthbuild/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.mpl20;
    maintainers = with lib.maintainers; [
      zoedsoupe
      konradmalik
    ];
  };
})
