{
  pkgs,
  fetchFromGitHub,
  rapids-logger,
  cudaMajorMinorVersion,
}:
if cudaMajorMinorVersion != "13.5" then
  pkgs.rapids-cmake
else
  (pkgs.rapids-cmake.override { inherit rapids-logger; }).overrideAttrs (
    finalAttrs: _: {
      version = "26.10.00";
      src = fetchFromGitHub {
        owner = "rapidsai";
        repo = "rapids-cmake";
        tag = "v${finalAttrs.version}";
        hash = "sha256-6w90XfVJPL05pMyVV2AaCi9PRkECfMDz3qM3Lfb3pc0=";
      };
    }
  )
