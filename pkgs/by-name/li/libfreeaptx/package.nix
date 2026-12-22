{
  lib,
  stdenv,
  fetchFromGitHub,
  testers,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "libfreeaptx";
  version = "0.2.2";

  src = fetchFromGitHub {
    owner = "regularhunter";
    repo = "libfreeaptx";
    tag = finalAttrs.version;
    hash = "sha256-ntbF0jz/ilOk45xMQxx00WJtJq4Wb7VyKE0eKvghYnY=";
  };

  outputs = [
    "out"
    "dev"
  ];

  postPatch = lib.optionalString stdenv.hostPlatform.isDarwin ''
    substituteInPlace Makefile \
      --replace-fail '-soname' '-install_name' \
      --replace-fail 'lib$(NAME).so' 'lib$(NAME).dylib'
  '';

  makeFlags = [
    "PREFIX=${placeholder "out"}"
    # disable static builds
    "ANAME="
    "AOBJECTS="
    "STATIC_UTILITIES="
  ];

  enableParallelBuilding = true;

  strictDeps = true;
  __structuredAttrs = true;

  postInstall = lib.optionalString stdenv.hostPlatform.isDarwin ''
    install_name_tool -change libfreeaptx.dylib.0 $out/lib/libfreeaptx.dylib.0 $out/bin/freeaptxdec
    install_name_tool -change libfreeaptx.dylib.0 $out/lib/libfreeaptx.dylib.0 $out/bin/freeaptxenc
    install_name_tool -id $out/lib/libfreeaptx.dylib $out/lib/libfreeaptx.dylib
    install_name_tool -id $out/lib/libfreeaptx.dylib.0 $out/lib/libfreeaptx.dylib.0
  '';

  passthru.tests.pkg-config = testers.testMetaPkgConfig finalAttrs.finalPackage;

  meta = {
    description = "Free Implementation of Audio Processing Technology codec (aptX)";
    license = lib.licenses.lgpl21Plus;
    homepage = "https://github.com/regularhunter/libfreeaptx";
    platforms = lib.platforms.unix;
    maintainers = [ ];
    pkgConfigModules = [ "libfreeaptx" ];
  };
})
