{
  lib,
  fetchFromGitHub,
  python3Packages,
}:
let
  pythonPackages = python3Packages.overrideScope (
    final: prev: {
      # mcp v2 breaks fastmcp-slim
      mcp = final.mcp_1;
    }
  );
in
python3Packages.buildPythonApplication (finalAttrs: {
  pname = "mcp-nixos";
  version = "3.0.2";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "utensils";
    repo = "mcp-nixos";
    tag = "v${finalAttrs.version}";
    hash = "sha256-dugBcQqUWItvuO3VYFANm/istcVwGilwzZ33cfaSW3g=";
  };

  build-system = [ pythonPackages.hatchling ];

  dependencies = with pythonPackages; [
    beautifulsoup4
    fastmcp
    requests
  ];

  nativeCheckInputs = with pythonPackages; [
    pytestCheckHook
    pytest-asyncio
    pytest-cov-stub
  ];

  disabledTestPaths = [
    # Requires network access
    "tests/test_integration.py"
  ];

  pythonImportsCheck = [ "mcp_nixos" ];

  meta = {
    description = "MCP server for NixOS";
    homepage = "https://github.com/utensils/mcp-nixos";
    changelog = "https://github.com/utensils/mcp-nixos/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
<<<<<<< HEAD
<<<<<<< HEAD
    maintainers = [ lib.maintainers.amadejkastelic ];
=======
<<<<<<< HEAD
<<<<<<< HEAD
    maintainers = [ lib.maintainers.amadejkastelic ];
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    maintainers = with lib.maintainers; [
      amadejkastelic
      jamesbrink
    ];
<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
    maintainers = [ lib.maintainers.amadejkastelic ];
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    mainProgram = "mcp-nixos";
  };
})
