{
  lib,
  buildNpmPackage,
  fetchFromGitHub,
  nix-update-script,
}:

buildNpmPackage (finalAttrs: {
  pname = "perplexity-mcp";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "0-unstable-2026-11-25";
=======
<<<<<<< HEAD
  version = "0-unstable-2026-11-25";
=======
  version = "0-unstable-2026-12-12";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "0-unstable-2026-12-12";
=======
  version = "0-unstable-2026-11-25";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  src = fetchFromGitHub {
    owner = "perplexityai";
    repo = "modelcontextprotocol";
<<<<<<< HEAD
<<<<<<< HEAD
    rev = "51c650ae75515583d976dd473fe98d2d296c0f48";
    hash = "sha256-qb8GSJUbmiWRcwsH1u6E/mQn4cpjvA9lGcO4pMFSqMs=";
=======
<<<<<<< HEAD
    rev = "51c650ae75515583d976dd473fe98d2d296c0f48";
    hash = "sha256-qb8GSJUbmiWRcwsH1u6E/mQn4cpjvA9lGcO4pMFSqMs=";
=======
    rev = "6986216d51d2028f34625cf65055e04f0d5e7096";
    hash = "sha256-nGuKYbqXPKwvhY2VNxIco3+IVdwIvF1zGa8H8Jqf5Q0=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    rev = "6986216d51d2028f34625cf65055e04f0d5e7096";
    hash = "sha256-nGuKYbqXPKwvhY2VNxIco3+IVdwIvF1zGa8H8Jqf5Q0=";
=======
    rev = "51c650ae75515583d976dd473fe98d2d296c0f48";
    hash = "sha256-qb8GSJUbmiWRcwsH1u6E/mQn4cpjvA9lGcO4pMFSqMs=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  npmDepsHash = "sha256-o/IQAIPrvprH+DIsoPZklXdWs6oPh0lQbidJJUddunc=";

  passthru = {
    updateScript = nix-update-script {
      extraArgs = [
        "--version=branch"
      ];
    };
  };

  meta = {
    description = "The official MCP server implementation for the Perplexity API Platform";
    homepage = "https://github.com/perplexityai/modelcontextprotocol";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ malik ];
    mainProgram = "perplexity-mcp";
    platforms = lib.platforms.all;
  };
})
