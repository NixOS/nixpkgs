{
  lib,
  stdenvNoCC,
  fetchFromGitHub,
  installFonts,
}:

stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "clarity-city";
  version = "1.0.0";

  __structuredAttrs = true;
  strictDeps = true;

  outputs = [
    "out"
    "webfont"
  ];

  src = fetchFromGitHub {
    owner = "vmware-archive";
    repo = "clarity-city";
    rev = "v${finalAttrs.version}";
    hash = "sha256-1POSdd2ICnyNNmGadIujezNK8qvARD0kkLR4yWjs5kA=";
  };

  nativeBuildInputs = [ installFonts ];

  meta = {
    description = "Open source sans-serif typeface";
    homepage = "https://github.com/vmware-archive/clarity-city";
    license = lib.licenses.ofl;
    platforms = lib.platforms.all;
    maintainers = with lib.maintainers; [ sagikazarmark ];
  };
})
