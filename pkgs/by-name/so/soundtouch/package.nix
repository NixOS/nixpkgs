{
  stdenv,
  lib,
  fetchFromCodeberg,
  autoreconfHook,
  testers,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "soundtouch";
  version = "2.4.1";

  src = fetchFromCodeberg {
    owner = "soundtouch";
    repo = "soundtouch";
    tag = finalAttrs.version;
    hash = "sha256-srSeFykj6jxAO2OaFCgA8J7SbD2REOKtRp3V17bCFQI=";
  };

  # Upstream forgot to bump the version for 2.4.1
  postPatch = ''
    substituteInPlace configure.ac \
      --replace-fail 'AC_INIT([SoundTouch],[2.4.0]' 'AC_INIT([SoundTouch],[${finalAttrs.version}]'
  '';

  nativeBuildInputs = [ autoreconfHook ];

  enableParallelBuilding = true;

  strictDeps = true;
  __structuredAttrs = true;

  passthru.tests.pkg-config = testers.testMetaPkgConfig finalAttrs.finalPackage;

  meta = {
    description = "Program and library for changing the tempo, pitch and playback rate of audio";
    homepage = "https://www.surina.net/soundtouch/";
    license = lib.licenses.lgpl21Plus;
    maintainers = [ ];
    mainProgram = "soundstretch";
    platforms = lib.platforms.all;
    pkgConfigModules = [ "soundtouch" ];
  };
})
