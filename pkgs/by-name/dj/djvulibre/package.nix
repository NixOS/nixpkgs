{
  lib,
  stdenv,
  fetchurl,
  autoreconfHook,
  libjpeg,
  libtiff,
  librsvg,
  libiconv,
  bashNonInteractive,
  versionCheckHook,
  testers,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "djvulibre";
  version = "3.5.30";

  src = fetchurl {
    url = "mirror://sourceforge/djvu/djvulibre-${finalAttrs.version}.tar.gz";
    hash = "sha256-7l5FfUz+vlZvlLmeXj08x/XHndt0HCrCui5FbwAylkQ=";
  };

  outputs = [
    "bin"
    "out"
    "dev"
    "lib"
    "man"
  ];

  postPatch = ''
    # As in https://sourceforge.net/p/djvu/djvulibre-git/ci/af7431e5b024cc24eb04f8609c271ae68542fd5e/
    substituteInPlace configure.ac \
      --replace-fail 'm4_define([v_mic], [29])' 'm4_define([v_mic], [30])'
    substituteInPlace djvulibre.spec \
      --replace-fail '%define version 3.5.29' '%define version 3.5.30'
  '';

  strictDeps = true;
  nativeBuildInputs = [
    autoreconfHook # because we modify configure.ac
    librsvg
  ];

  buildInputs = [
    libjpeg
    libtiff
    libiconv
    bashNonInteractive
  ];

  enableParallelBuilding = true;

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;
  versionCheckProgram = "${placeholder "bin"}/bin/djvumake";

  passthru.tests.pkg-config = testers.testMetaPkgConfig finalAttrs.finalPackage;

  __structuredAttrs = true;

  meta = {
    description = "Big set of CLI tools to make/modify/optimize/show/export DJVU files";
    homepage = "https://djvu.sourceforge.net";
    license = lib.licenses.gpl2Plus;
    maintainers = with lib.maintainers; [ Anton-Latukha ];
    platforms = lib.platforms.all;
    pkgConfigModules = [ "ddjvuapi" ];
  };
})
