{
  lib,
  stdenv,
  doxygen,
  fetchFromGitLab,
  meson,
  ninja,
  pcre2,
  pkg-config,
  python3,
  serd,
  zix,
  testers,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "sord";
  version = "0.16.22";

  src = fetchFromGitLab {
    owner = "drobilla";
    repo = "sord";
    tag = "v${finalAttrs.version}";
    hash = "sha256-XrtYKc/7oD/4XrWduokILeWgNIY0QrRDj36s50LOK80=";
  };

  outputs = [
    "out"
    "dev"
    "doc"
    "man"
  ];

  nativeBuildInputs = [
    doxygen
    meson
    ninja
    pkg-config
    python3
  ];
  buildInputs = [ pcre2 ];
  propagatedBuildInputs = [
    serd
    zix
  ];

  strictDeps = true;

  passthru.tests.pkg-config = testers.testMetaPkgConfig finalAttrs.finalPackage;

  __structuredAttrs = true;

  doCheck = true;

  meta = {
    homepage = "http://drobilla.net/software/sord";
    description = "Lightweight C library for storing RDF data in memory";
    license = with lib.licenses; [
      bsd0
      isc
    ];
    maintainers = [ ];
    platforms = lib.platforms.unix;
    pkgConfigModules = [ "sord-0" ];
  };
})
