{
  lib,
  buildGoModule,
  fetchFromGitHub,
  git,
  stdenv,
  testers,
  manifest-tool,
}:

buildGoModule (finalAttrs: {
  pname = "manifest-tool";
  version = "2.2.2";
  modRoot = "v2";

  src = fetchFromGitHub {
    owner = "estesp";
    repo = "manifest-tool";
    tag = "v${finalAttrs.version}";
    hash = "sha256-hY+cNGjNWPlJAyOBdc5P52M3Ab6wpn7wEDLUbBz8ogk=";
    leaveDotGit = true;
    postFetch = ''
      git -C $out rev-parse HEAD > $out/.git-revision
      rm -rf $out/.git
    '';
  };

  vendorHash = null;

  nativeBuildInputs = [ git ];

  ldflags = [
    "-s"
    "-w"
    "-X main.version=${finalAttrs.version}"
  ]
  ++ lib.optionals stdenv.hostPlatform.isStatic [
    "-linkmode=external"
    "-extldflags"
    "-static"
  ];

  preConfigure = ''
    export ldflags+=("-X main.gitCommit=$(cat .git-revision)")
  '';

  tags = lib.optionals stdenv.hostPlatform.isStatic [
    "cgo"
    "netgo"
    "osusergo"
    "static_build"
  ];

  passthru.tests.version = testers.testVersion {
    package = manifest-tool;
  };

  __structuredAttrs = true;

  meta = {
    description = "Command line tool to create and query container image manifest list/indexes";
    mainProgram = "manifest-tool";
    homepage = "https://github.com/estesp/manifest-tool";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ tricktron ];
  };
})
