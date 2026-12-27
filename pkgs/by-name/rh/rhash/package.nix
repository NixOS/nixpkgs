{
  lib,
  stdenv,
  fetchFromGitHub,
  which,
  enableStatic ? stdenv.hostPlatform.isStatic,
  gettext,
}:

stdenv.mkDerivation (finalAttrs: {
  version = "1.4.7";
  pname = "rhash";

  src = fetchFromGitHub {
    owner = "rhash";
    repo = "RHash";
    tag = "v${finalAttrs.version}";
    hash = "sha256-zTU5cPl6VCRP2cb9ZPQLb/Nm6UwKEuwTsZSIbKHm5yY=";
  };

  patches = [
    # Fix install name on Darwin.
    # Can be dropped once https://github.com/rhash/RHash/pull/340 has been merged into a release.
    ./fix-darwin-install-name.patch
  ];

  nativeBuildInputs = [ which ];
  buildInputs = lib.optionals stdenv.hostPlatform.isFreeBSD [ gettext ];

  strictDeps = true;

  # configure script is not autotools-based, doesn't support these options
  dontAddStaticConfigureFlags = true;

  configurePlatforms = [ ];

  configureFlags = [
    "--ar=${stdenv.cc.targetPrefix}ar"
    "--target=${stdenv.hostPlatform.config}"
    "--disable-shani"
    (lib.enableFeature enableStatic "static")
    (lib.enableFeature enableStatic "lib-static")
  ];

  doCheck = true;

  checkTarget = "test-full";

  installTargets = [
    "install"
    "install-lib-headers"
  ]
  ++ lib.optionals (!enableStatic && !stdenv.hostPlatform.isWindows) [
    "install-lib-so-link"
  ];

  __structuredAttrs = true;

  meta = {
    homepage = "https://rhash.sourceforge.net/";
    description = "Console utility and library for computing and verifying hash sums of files";
    license = lib.licenses.bsd0;
    platforms = lib.platforms.all;
    maintainers = with lib.maintainers; [ graysontinker ];
  };
})
