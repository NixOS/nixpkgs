{
  lib,
  buildNpmPackage,
  fetchFromGitHub,
}:

buildNpmPackage {
  pname = "godot-mcp";
  version = "0-unstable-2026-04-16";

  src = fetchFromGitHub {
    owner = "Coding-Solo";
    repo = "godot-mcp";
    rev = "1209744fad78f3998f98c7394fd0f6ef50da5281";
    hash = "sha256-WeGckXIW2DPZ1V3FWU0b4WS2VDPJdyo/+trdoHgj1Pg=";
  };

  npmDepsHash = "sha256-9F2QW8+IQiL+qZ4EXSq1pgk3DMmES8aAP3CAwL+fDfc=";

  npmInstallFlags = [
    "--ignore-scripts"
  ];

  npmBuildFlags = [
    "run"
    "build"
  ];

  doCheck = false;

  meta = {
    description = "MCP server for interfacing with Godot game engine";
    longDescription = ''
      A Model Context Protocol (MCP) server for interacting with the Godot
      game engine. Enables AI assistants to launch the Godot editor, run
      projects, capture debug output, and control project execution.
    '';
    mainProgram = "godot-mcp";
    homepage = "https://github.com/Coding-Solo/godot-mcp";
    license = lib.licenses.mit;
<<<<<<< HEAD
<<<<<<< HEAD
    maintainers = [ ];
=======
<<<<<<< HEAD
    maintainers = [ ];
=======
    maintainers = [ lib.maintainers.ten-garcia ];
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    maintainers = [ lib.maintainers.ten-garcia ];
=======
    maintainers = [ ];
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    platforms = lib.platforms.all;
  };
}
