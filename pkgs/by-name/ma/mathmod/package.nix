{
  lib,
  stdenv,
  fetchFromGitHub,
  fetchpatch,
  libsForQt5,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "mathmod";
  version = "13.0";

  src = fetchFromGitHub {
    owner = "parisolab";
    repo = "mathmod";
    tag = finalAttrs.version;
    hash = "sha256-+UR8Tk20StplyNqPDNxR0HfjAzAru4r+WtVsW81LR9c=";
  };

  patches = [
    ./fix-paths.patch
    (fetchpatch {
      # fix X > Y > Z comparison logic (which causes a compile error on darwin)
      name = "fix-comparison.patch";
      url = "https://github.com/parisolab/mathmod/commit/ddf9239f10fb0e07603297c06a23b7adeae8e323.patch";
      hash = "sha256-jB9y3xPwlcQYRQTnqcePjAZGycC1BpWhkT1GhgVJims=";
    })
    (fetchpatch {
      # gcc16 uses C++20 by default
      # See: https://github.com/parisolab/mathmod/pull/293
      name = "fix-c++20-lerp-conflict.patch";
      url = "https://github.com/parisolab/mathmod/commit/4c0a610690a4e071c0cff31b5f3338baafd654aa.patch";
      hash = "sha256-By+eoIUxMyVwVGX7gwX40mPlCXpVBWBBQ8xf2LaUs+c=";
    })
  ];

  postPatch = ''
    substituteInPlace MathMod.pro \
      --replace-fail "@out@" "$out"
  '';

  strictDeps = true;
  __structuredAttrs = true;

  nativeBuildInputs = with libsForQt5; [
    qmake
    wrapQtAppsHook
  ];

  buildInputs = [ libsForQt5.qtbase ];

  meta = {
    changelog = "https://github.com/parisolab/mathmod/releases/tag/${finalAttrs.version}";
    description = "Mathematical modelling software";
    homepage = "https://github.com/parisolab/mathmod";
    license = lib.licenses.gpl2Plus;
    mainProgram = "MathMod";
    maintainers = with lib.maintainers; [ tomasajt ];
    platforms = lib.platforms.unix;
  };
})
