{
  lib,
  stdenv,
  fetchurl,
  bashNonInteractive,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "netsurf-buildsystem";
  version = "1.11";

  src = fetchurl {
    url = "https://download.netsurf-browser.org/libs/releases/buildsystem-${finalAttrs.version}.tar.gz";
    hash = "sha256-lm/KfsGie0cd0a5pHZorRvh+YaybW3XljAEWiDqN57c=";
  };

  strictDeps = true;
  __structuredAttrs = true;

  # Shebang of citools/jenkins-build.sh
  buildInputs = [ bashNonInteractive ];

  makeFlags = [
    "PREFIX=$(out)"
  ];

  meta = {
    homepage = "https://www.netsurf-browser.org/";
    description = "NetSurf browser shared build system";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ fgaz ];
    platforms = lib.platforms.unix;
  };
})
