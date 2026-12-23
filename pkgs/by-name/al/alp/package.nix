{
  lib,
  buildGoModule,
  fetchFromGitHub,
  runCommand,
  alp,
}:

buildGoModule (finalAttrs: {
  pname = "alp";
  version = "2.0.0";

  src = fetchFromGitHub {
    owner = "gernotfeichter";
    repo = "alp";
    tag = finalAttrs.version;
    hash = "sha256-FoGsa8z3XIbAME0AGCAYLTpSPMHYySdNJPcBaqgQ7CE=";
  };
  vendorHash = "sha256-vhFXh0VaWwS/MQ40n+y6J6Iuljf+yTSP3w6l/tGHfKY=";

  sourceRoot = "${finalAttrs.src.name}/linux";

  # Executing Go commands directly in checkPhase and buildPhase below,
  # because the default testsuite runs all go tests, some of which require docker.
  # Docker is too expensive for https://github.com/NixOS/ofborg.
  checkPhase = ''
    runHook preCheck

    go test -run Test_main_init

    runHook postCheck
  '';

  buildPhase = ''
    runHook preBuild

    go build -o $GOPATH/bin/alp main.go

    runHook postBuild
  '';

  passthru.tests = {
    test-version = runCommand "alp-test" { } ''
      ${alp}/bin/alp version > $out
      cat $out | grep '${finalAttrs.version}'
    '';
  };

  meta = {
    description = "Convenient authentication method that lets you use your android device as a key for your Linux machine";
    homepage = "https://github.com/gernotfeichter/alp";
    license = lib.licenses.gpl2Only;
    mainProgram = "alp";
    maintainers = with lib.maintainers; [ gernotfeichter ];
  };
})
