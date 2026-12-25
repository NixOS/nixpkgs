{
  config,
  lib,
  stdenv,
  fetchFromGitHub,
  pkg-config,
  autoreconfHook,
  librdf_raptor2,
  doCheck ? config.doCheckByDefault or false,
  ladspaPlugins,
  testers,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "lrdf";
  version = "0.6.1";

  src = fetchFromGitHub {
    owner = "swh";
    repo = "LRDF";
    tag = "v${finalAttrs.version}";
    hash = "sha256-pF3RkzN0p2Ep4j8ZnhC7LSWA2THgX59CaVgBj5abnwM=";
  };

  postPatch = ''
    substituteInPlace configure.ac \
      --replace-fail 'AM_INIT_AUTOMAKE(liblrdf, 0.5.0)' 'AM_INIT_AUTOMAKE(liblrdf, ${finalAttrs.version})'
  ''
  + lib.optionalString finalAttrs.finalPackage.doCheck ''
    sed -i -e 's:usr/local:${ladspaPlugins}:' examples/{instances,remove}_test.c
  '';

  nativeBuildInputs = [
    autoreconfHook
    pkg-config
  ];

  propagatedBuildInputs = [ librdf_raptor2 ];

  strictDeps = true;

  inherit doCheck;

  enableParallelBuilding = true;

  passthru.tests.pkg-config = testers.testMetaPkgConfig finalAttrs.finalPackage;

  __structuredAttrs = true;

  meta = {
    description = "Lightweight RDF library with special support for LADSPA plugins";
    homepage = "https://sourceforge.net/projects/lrdf/";
    license = lib.licenses.gpl2;
    maintainers = [ ];
    platforms = lib.platforms.unix;
    pkgConfigModules = [ "lrdf" ];
  };
})
