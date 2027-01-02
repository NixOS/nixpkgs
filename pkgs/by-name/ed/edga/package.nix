{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  python3,
  versionCheckHook,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "edga";
  version = "0.4.2";

  strictDeps = true;
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "AppThreat";
    repo = "edga";
    tag = "v${finalAttrs.version}";
    fetchSubmodules = true;
    hash = "sha256-eK0+37x04QlqPdcpPN3H812nIolwqCA4FggQS/LR8iA=";
  };

  postPatch = ''
    substituteInPlace CMakeLists.txt \
      --replace-fail 'add_link_options("$<$<CONFIG:Release>:-static>" "$<$<CONFIG:Release>:-s>")' ""
  '';

  nativeBuildInputs = [
    cmake
    python3
  ];

  nativeCheckInputs = [
    (python3.withPackages (ps: [ ps.jsonschema ]))
  ];

  doCheck = true;

  checkPhase = ''
    runHook preCheck

    python3 ../tests/run.py --edga ./bin/edga

    runHook postCheck
  '';

  # edga_main.cpp uses --edga-version rather than --version
  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;
  versionCheckProgramArg = "--edga-version";

  meta = {
    description = "EDG C/C++ front end with a JSON back end for AppThreat static analysis";
    homepage = "https://github.com/AppThreat/edga";
    changelog = "https://github.com/AppThreat/edga/releases/tag/${finalAttrs.src.tag}";
    license = with lib.licenses; [ asl20 ];
    teams = with lib.teams; [ ngi ];
    mainProgram = "edga";
  };
})
