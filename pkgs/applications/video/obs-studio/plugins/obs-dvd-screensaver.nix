{
  lib,
  stdenv,
  fetchpatch,
  fetchFromGitHub,
  cmake,
  obs-studio,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "obs-dvd-screensaver";
  version = "0.1.0";

  src = fetchFromGitHub {
    owner = "wimpysworld";
    repo = "obs-dvd-screensaver";
    tag = finalAttrs.version;
    hash = "sha256-eUfy3m0r/sLrGLbp3en1ofcVVWZ+t2rZ4knjwfrorhw=";
  };
  strictDeps = true;
  nativeBuildInputs = [ cmake ];
  buildInputs = [ obs-studio ];

  patches = [
    # With fix from user: https://github.com/wimpysworld/obs-dvd-screensaver/pull/6
    ./obs-dvd-screensaver-fix-obs_properties_add_button.patch
    # Fix build with OBS 33
    # https://github.com/wimpysworld/obs-dvd-screensaver/pull/8
    ./obs-dvd-screensaver-obs-33-image-file.patch
  ];

  meta = {
    description = "DVD screen saver for OBS Studio";
    homepage = "https://github.com/wimpysworld/obs-dvd-screensaver";
    maintainers = with lib.maintainers; [ flexiondotorg ];
    license = lib.licenses.gpl2Only;
    inherit (obs-studio.meta) platforms;
  };
})
