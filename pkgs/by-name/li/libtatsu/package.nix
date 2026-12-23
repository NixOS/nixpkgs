{
  lib,
  stdenv,
  fetchFromGitHub,
  autoreconfHook,
  pkg-config,
  libplist,
  libimobiledevice-glue,
  curl,
  testers,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "libtatsu";
  version = "1.2.0";

  strictDeps = true;
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "libimobiledevice";
    repo = "libtatsu";
    tag = finalAttrs.version;
    hash = "sha256-0+f6oIrMY/q5oWTMiUEayEO8f0UsyzpJ+yJoSydwvcg=";
  };

  preAutoreconf = ''
    echo ${finalAttrs.version} > .tarball-version
    export PACKAGE_VERSION=${finalAttrs.version}
  '';

  nativeBuildInputs = [
    autoreconfHook
    pkg-config
  ];

  buildInputs = [
    libplist
    libimobiledevice-glue
    curl
  ];

  passthru.tests.pkg-config = testers.testMetaPkgConfig finalAttrs.finalPackage;

  meta = {
    description = "Library handling the communication with Apple's Tatsu Signing Server (TSS)";
    homepage = "https://github.com/libimobiledevice/libtatsu";
    license = lib.licenses.lgpl21Plus;
    platforms = lib.platforms.unix;
    maintainers = with lib.maintainers; [ nxm ];
    pkgConfigModules = [ "libtatsu-1.0" ];
  };
})
