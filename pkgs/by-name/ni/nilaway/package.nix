{
  lib,
  buildGoLatestModule,
  fetchFromGitHub,
  unstableGitUpdater,
}:

buildGoLatestModule {
  pname = "nilaway";
  version = "0-unstable-2025-03-07";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "uber-go";
    repo = "nilaway";
    rev = "19305c7c699bd0d370acd26d6769df1d7af8fb29";
    hash = "sha256-99L9dF76vZbh1NdXtKu5Bcnnca94Roybm3q18SDmZAk=";
  };

  vendorHash = "sha256-pthCLpy5pISKwdmeaJxPq8BxJLUwLwS2/hGMBt6/O4I=";

  subPackages = [ "cmd/nilaway" ];
  excludedPackages = [ "tools" ];

  ldflags = [
    "-s"
  ];

  preCheck = ''
    # test all paths
    unset subPackages
  '';

  passthru.updateScript = unstableGitUpdater { };

  meta = {
    description = "Static Analysis tool to detect potential Nil panics in Go code";
    homepage = "https://github.com/uber-go/nilaway";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [
      prit342
      jk
    ];
    mainProgram = "nilaway";
  };
}
