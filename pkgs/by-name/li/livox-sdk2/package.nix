{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "livox-sdk2";

  version = "1.5.2";

  src = fetchFromGitHub {
    owner = "Livox-SDK";
    repo = "Livox-SDK2";
    # Missing version tag. See the commit:
    # https://github.com/Livox-SDK/Livox-SDK2/commit/c0796f04c143143899c87a773d9f6b7136453c0b
    rev = "c0796f04c143143899c87a773d9f6b7136453c0b";
    hash = "sha256-eahbd5Nc2hwRx/hkHelVwyiZnUn3W/iQ3K2DyHtaHX8=";
  };

  __structuredAttrs = true;
  strictDeps = true;

  nativeBuildInputs = [ cmake ];

  cmakeFlags = [
    # Configuration fails with cmake 4.x as cmake_minimum_required is 3.0 in the source.
    "-DCMAKE_POLICY_VERSION_MINIMUM=3.5"
  ];

  meta = {
    description = "Software development kit designed for all Livox lidars such as HAP and Mid-360";
    homepage = "https://github.com/Livox-SDK/Livox-SDK2";
    changelog = "https://github.com/Livox-SDK/Livox-SDK2/blob/${finalAttrs.src.rev}/CHANGELOG.md";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ m15a ];
    platforms = lib.platforms.linux;
  };
})
