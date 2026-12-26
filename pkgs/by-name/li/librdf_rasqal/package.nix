{
  lib,
  stdenv,
  fetchurl,
  librdf_raptor2,
  gmp,
  pkg-config,
  libxml2,
  perl,
  testers,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "rasqal";
  version = "0.9.33";

  src = fetchurl {
    url = "https://download.librdf.org/source/rasqal-${finalAttrs.version}.tar.gz";
    hash = "sha256-aSTJrGVwvSQalmn4O0Z8cooyJHC/NPSy2k9pSSzP2Xw=";
  };

  strictDeps = true;
  __structuredAttrs = true;

  nativeBuildInputs = [ pkg-config ];

  buildInputs = [
    gmp
    libxml2
  ];

  propagatedBuildInputs = [ librdf_raptor2 ];

  postInstall = "rm -rvf $out/share/gtk-doc";

  nativeCheckInputs = [ perl ];
  doCheck = false; # fails with "No testsuite plan file sparql-query-plan.ttl could be created in build/..."
  doInstallCheck = false; # fails with "rasqal-config does not support (--help|--version)"

  passthru.tests = {
    # rasqal-config --version just checks the pkg-config module.
    # That check is broken, checking the pkg-config ourselves is a good replacement.
    pkg-config = testers.testMetaPkgConfig finalAttrs.finalPackage;
  };

  # rasqal-config runs on the build platform
  postFixup = ''
    patchShebangs --build $out/bin/rasqal-config
  '';

  meta = {
    description = "Library that handles Resource Description Framework (RDF)";
    homepage = "https://librdf.org/rasqal";
    license = with lib.licenses; [
      lgpl21
      asl20
    ];
    maintainers = [ ];
    platforms = lib.platforms.unix;
    pkgConfigModules = [ "rasqal" ];
  };
})
