{
  lib,
  stdenv,
  fetchFromGitHub,
  closureExtension ? true,
  experimentalExtension ? false,
  testers,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "edn.c";
  version = "0-unstable-2026-12-04";
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "DotFox";
    repo = "edn.c";
    rev = "3748ace57a6a883d6976988db7e95bebca615019";
    hash = "sha256-l+iw+UdYpvHzxzJTqLyF9jski/j3fahof/rjJO4s/pQ=";
  };

  strictDeps = true;

  outputs = [
    "out"
    "dev"
    "doc"
  ];

  makeFlags = [
    "PREFIX=${placeholder "out"}"
    "LIBDIR=${placeholder "out"}/lib"
    "INCLUDEDIR=${placeholder "dev"}/include"
    "PKGCONFIGDIR=${placeholder "dev"}/lib/pkgconfig"
  ]
  ++ lib.optional closureExtension "CLOJURE_EXTENSION=1"
  ++ lib.optional experimentalExtension "EXPERIMENTAL_EXTENSION=1";

  # `all` builds libedn.a; `shared` builds libedn.so (so `all` isn’t “all”)
  buildFlags = [
    "all"
    "shared"
  ];

  doCheck = true;

  postInstall = ''
    install -m444 -Dt "$out/share/licenses/edn.c" LICENSE
    # Manpages aren’t included & all docs are unfortunately living in one giant
    # README
    install -m444 -Dt "$doc/share/doc/edn.c" README.md
  '';

  passthru.tests = {
    pkg-config = testers.testMetaPkgConfig finalAttrs.finalPackage;
  };

  meta = {
    description = "Fast, zero-copy EDN (Extensible Data Notation) reader and writer written in C11 with SIMD acceleration";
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
