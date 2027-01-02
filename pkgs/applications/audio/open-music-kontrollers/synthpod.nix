{
  lib,
  stdenv,
  fetchgit,
  meson,
  ninja,
  pkg-config,
  cairo,
  fontconfig,
  glew,
  libGL,
  libGLU,
  libjack2,
  libvterm-neovim,
  libx11,
  libxcb,
  libxcb-wm,
  libxext,
  lilv,
  lv2,
  makeFontsConf,
  serd,
  sord,
  sratom,
  xcbutilxrm,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "synthpod";
  version = "0.1.6715";

  src = fetchgit {
    url = "https://git.ventosus.ch/synthpod";
    rev = "54c285cfe0fbd80dc574101a8a2952cf3374fc38";
    hash = "sha256-DDx/OGjX+xO6H0L+wSrlFEi8f0kozQ9Jm6mLlo07q6s=";
  };

  strictDeps = true;
  __structuredAttrs = true;

  nativeBuildInputs = [
    fontconfig
    meson
    ninja
    pkg-config
  ];

  buildInputs = [
    cairo
    fontconfig
    glew
    libGL
    libGLU
    libjack2
    libvterm-neovim
    libx11
    libxcb
    libxcb-wm
    libxext
    lilv
    lv2
    serd
    sord
    sratom
    xcbutilxrm
  ];

  nativeCheckInputs = [
    lv2
    sord
  ];

  doCheck = true;

  # d2tk's tests check with fc-list that its fonts are installed; they are
  # bundled in the source
  env.FONTCONFIG_FILE = makeFontsConf {
    fontDirectories = [ "${finalAttrs.src}/subprojects/d2tk/ttf" ];
  };

  meta = {
    description = "Lightweight Nonlinear LV2 Plugin Container";
    homepage = "https://www.ventosus.ch/synthpod/";
    license = lib.licenses.artistic2;
    maintainers = [ lib.maintainers.magnetophon ];
    platforms = lib.platforms.linux;
  };
})
