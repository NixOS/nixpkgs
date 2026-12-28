{
  pkgs,
  fetchFromGitHub,
  rapids-cmake,
  cudaMajorMinorVersion,
}:
if cudaMajorMinorVersion != "13.5" then
  pkgs.rapids-logger
else
  (pkgs.rapids-logger.override { inherit rapids-cmake; }).overrideAttrs (
    finalAttrs: _: {
      version = "0.3.0";
      src = fetchFromGitHub {
        owner = "rapidsai";
        repo = "rapids-logger";
        tag = "v${finalAttrs.version}";
        hash = "sha256-YRGq5KtVvpi8liLMjrYSsG1PvBxUDD394Kz7LTaLWH0=";
      };
    }
  )
