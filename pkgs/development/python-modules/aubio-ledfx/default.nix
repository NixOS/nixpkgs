{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  ffmpeg-headless,
  libsamplerate,
  libsndfile,
  meson-python,
  numpy,
  pkg-config,
  pytestCheckHook,
  rubberband,
  setuptools,
  stdenv,
}:

buildPythonPackage (finalAttrs: {
  pname = "aubio-ledfx";
  version = "1.1.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "LedFx";
    repo = "aubio-ledfx";
    tag = "v${finalAttrs.version}";
    hash = "sha256-VuwUfJ08j5F1TpjSqw8jR39mklGZJd8H67Xlzdma+7U=";
  };

  build-system = [
    meson-python
    setuptools
  ];

  dependencies = [ numpy ];

  nativeBuildInputs = [ pkg-config ];

  buildInputs = [
    libsamplerate
    libsndfile
  ]
  ++ lib.optionals stdenv.targetPlatform.isLinux [
    ffmpeg-headless
  ]
  ++ lib.optionals (!stdenv.targetPlatform.isLinux) [
    rubberband
  ];

  nativeCheckInputs = [ pytestCheckHook ];

  pythonImportsCheck = [ "aubio" ];

  meta = {
    description = "Collection of tools for music analysis";
    homepage = "https://github.com/LedFx/aubio-ledfx";
    license = lib.licenses.gpl3Plus;
    maintainers = with lib.maintainers; [ SuperSandro2000 ];
  };
})
