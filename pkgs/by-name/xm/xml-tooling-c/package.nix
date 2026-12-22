{
  lib,
  stdenv,
  fetchFromCodeberg,
  autoreconfHook,
  pkg-config,
  boost,
  curl,
  openssl,
  log4shib,
  xercesc,
  xml-security-c,
  unstableGitUpdater,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "xml-tooling-c";
  version = "3.3.1";

  src = fetchFromCodeberg {
    owner = "Shibboleth";
    repo = "cpp-xmltooling";
    tag = finalAttrs.version;
    hash = "sha256-5aQTWY7OybcVVkQmiJ8dv3haJiEFf5MAmHksVvKmypg=";
  };

  buildInputs = [
    boost
    curl
    openssl
    log4shib
    xercesc
    xml-security-c
  ];

  nativeBuildInputs = [
    autoreconfHook
    pkg-config
  ];

  configureFlags = [
    "--with-boost=${boost.dev}"
  ];

  env = lib.optionalAttrs stdenv.hostPlatform.isDarwin { CXXFLAGS = "-std=c++14"; };

  enableParallelBuilding = true;

  passthru.updateScript = unstableGitUpdater { };

  meta = {
    description = "Low-level library that provides a high level interface to XML processing for OpenSAML 2";
    platforms = lib.platforms.unix;
    license = lib.licenses.asl20;
    maintainers = [ lib.maintainers.sigmanificient ];
  };
})
