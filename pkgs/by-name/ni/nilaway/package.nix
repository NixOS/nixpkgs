{
  lib,
  buildGoLatestModule,
  fetchFromGitHub,
  unstableGitUpdater,
}:

buildGoLatestModule {
  pname = "nilaway";
  version = "0-unstable-2026-12-13";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "uber-go";
    repo = "nilaway";
    rev = "e1d86f105b6d1df2557354f64289c69d4c257964";
    hash = "sha256-SIMu7aBNauRF7tDIP2xvlagNdGFdQ3dYPI6G5Tv7Nmk=";
  };

  vendorHash = "sha256-zI8rEKJ6VcVXJ6Oml34cQyM6crkDVYLuaO9FJgWn0Kg=";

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
