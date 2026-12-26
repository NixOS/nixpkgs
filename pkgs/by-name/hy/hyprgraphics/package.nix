{
  lib,
  gcc16Stdenv,
  fetchFromGitHub,
  nix-update-script,
  cmake,
  pkg-config,
  cairo,
  file,
  freefont_ttf,
  giflib,
  hyprutils,
  libGL,
  libdrm,
  libjpeg,
  libjxl,
  librsvg,
  libspng,
  libwebp,
  makeFontsConf,
  pango,
}:

gcc16Stdenv.mkDerivation (finalAttrs: {
  pname = "hyprgraphics";
  version = "0.8.0";

  src = fetchFromGitHub {
    owner = "hyprwm";
    repo = "hyprgraphics";
    tag = "v${finalAttrs.version}";
    hash = "sha256-AbJVB88enocK6i0rtpWI/qodiyurre5bal710sAFj+A=";
  };

  nativeBuildInputs = [
    cmake
    pkg-config
  ];

  propagatedBuildInputs = [
    cairo
    hyprutils
    libGL
    pango
  ];

  buildInputs = [
    file
    giflib
    libdrm
    libjpeg
    libjxl
    librsvg
    libspng
    libwebp
  ];

  outputs = [
    "out"
    "dev"
  ];

  doCheck = true;

  # Text rendering tests require a configured font environment.
  preCheck = ''
    export FONTCONFIG_FILE=${
      makeFontsConf {
        fontDirectories = [ freefont_ttf ];
      }
    }
    export XDG_CACHE_HOME="$TMPDIR"
  '';

  strictDeps = true;

  cmakeBuildType = "RelWithDebInfo";
  separateDebugInfo = true;

  passthru = {
    updateScript = nix-update-script { };
  };

  meta = {
    homepage = "https://github.com/hyprwm/hyprgraphics";
    changelog = "https://github.com/hyprwm/hyprgraphics/releases/tag/${finalAttrs.src.tag}";
    description = "Cpp graphics library for Hypr* ecosystem";
    license = lib.licenses.bsd3;
    platforms = lib.platforms.linux ++ lib.platforms.freebsd;
    teams = [ lib.teams.hyprland ];
  };
})
