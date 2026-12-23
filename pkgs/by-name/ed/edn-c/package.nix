{
  lib,
  stdenv,
  fetchFromGitHub,
  docutils,
  closureExtension ? true,
  experimentalExtension ? false,
  testers,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "edn.c";
  version = "1.12.2";
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "DotFox";
    repo = "edn.c";
    tag = finalAttrs.version;
    hash = "sha256-+ASQHUahplIQfeHZqBVVTc0QQ0pcd8dbEUkiR1KSgVA=";
  };

  strictDeps = true;

  nativeBuildInputs = [
    docutils
  ];

  outputs = [
    "out"
    "dev"
    "man"
  ];

  makeFlags = [
    "PREFIX=${placeholder "out"}"
    "LIBDIR=${placeholder "out"}/lib"
    "INCLUDEDIR=${placeholder "dev"}/include"
    "PKGCONFIGDIR=${placeholder "dev"}/lib/pkgconfig"
    "MANDIR=${placeholder "man"}/share/man"
  ]
  ++ lib.optional closureExtension "CLOJURE_EXTENSION=1"
  ++ lib.optional experimentalExtension "EXPERIMENTAL_EXTENSION=1";

  # `all` builds libedn.a; `shared` builds libedn.so (so `all` isn’t “all”)
  buildFlags = [
    "all"
    "shared"
    "man"
  ];

  doCheck = true;

  postInstall = ''
    install -m444 -Dt "$out/share/licenses/edn.c" LICENSE
  '';

  passthru.tests = {
    pkg-config = testers.testMetaPkgConfig finalAttrs.finalPackage;
  };

  meta = {
    description = "C11 library for reading and writing EDN (Extensible Data Notation), the data format used by Clojure";
    license = lib.licenses.mit;
    homepage = "https://github.com/DotFox/edn.c";
    # Upstream says Windows is supported via CMake which we use GNU Make. I
    # have no hardware to test that setup (& no interest in the effort
    # required).
    platforms = lib.platforms.unix;
    pkgConfigModules = [ "edn" ];
    maintainers = with lib.maintainers; [ toastal ];
  };
})
