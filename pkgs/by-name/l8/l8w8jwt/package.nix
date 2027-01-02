{
  lib,
  stdenv,
  fetchFromCodeberg,
  cmake,
  perl,
  python3,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "l8w8jwt";
  version = "2.8.0";

  src = fetchFromCodeberg {
    owner = "GlitchedPolygons";
    repo = "l8w8jwt";
    tag = finalAttrs.version;
    fetchSubmodules = true;
    hash = "sha256-KCy7np1/K+DrrEfn8NVV2uP1Hogy0NVbhamDzhRP3sU=";
  };

  nativeBuildInputs = [
    cmake
    perl
    # vendored mbedtls 4.x generates sources at build time with Python scripts
    (python3.withPackages (ps: [
      ps.jinja2
      ps.jsonschema
    ]))
  ];

  cmakeFlags = [
    "-DL8W8JWT_PACKAGE=On"
    (lib.cmakeBool "L8W8JWT_ENABLE_TESTS" finalAttrs.finalPackage.doCheck)
  ];

  # chillibuff header isn't installed correctly
  preConfigure = ''
    mv lib/chillbuff/include/chillbuff.h include/
  '';

  doCheck = true;
  checkPhase = ''
    runHook preCheck
    ./run_tests
    runHook postCheck
  '';

  installPhase = ''
    runHook preInstall

    mkdir -p -m777 $out/include $out/lib64
    cp -pr $src/include/l8w8jwt $out/include
    cp -pr l8w8jwt/bin/release/libl8w8jwt.a $out/lib64

    runHook postInstall
  '';

  meta = {
    description = "Minimal, OpenSSL-less and super lightweight JWT library written in C";
    homepage = "https://codeberg.org/GlitchedPolygons/l8w8jwt";
    changelog = "https://codeberg.org/GlitchedPolygons/l8w8jwt/releases/tag/${finalAttrs.version}";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ jherland ];
    platforms = lib.platforms.unix;
  };
})
