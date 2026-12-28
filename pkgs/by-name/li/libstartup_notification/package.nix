{
  lib,
  stdenv,
  fetchurl,
  libx11,
  libxcb,
  pkg-config,
  libxcb-util,
  testers,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "libstartup-notification";
  version = "0.12";
  src = fetchurl {
    url = "https://www.freedesktop.org/software/startup-notification/releases/startup-notification-${finalAttrs.version}.tar.gz";
    hash = "sha256-PDkffpMMWDCVBFzS0Q63OmTwhcf96dJg8mUsfLPPvko=";
  };

  configureFlags = lib.optionals (stdenv.buildPlatform != stdenv.hostPlatform) [
    "lf_cv_sane_realloc=yes"
  ];

  nativeBuildInputs = [ pkg-config ];
  buildInputs = [
    libx11
    libxcb
    libxcb-util
  ];

  strictDeps = true;
  __structuredAttrs = true;

  passthru.tests.pkg-config = testers.testMetaPkgConfig finalAttrs.finalPackage;

  meta = {
    homepage = "https://www.freedesktop.org/software/startup-notification";
    description = "Application startup notification and feedback library";
    license = lib.licenses.lgpl2;
    pkgConfigModules = [ "libstartup-notification-1.0" ];
  };
})
