{
  lib,
  stdenv,
  fetchurl,
  python3,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "onenetd";
  version = "13";

  src = fetchurl {
    url = "https://offog.org/files/onenetd-${finalAttrs.version}.tar.gz";
    hash = "sha256-m7fpnvOoibMgbQkVa9umOR+Z3LwbC8OGJVpsPgFA71g=";
  };

  __structuredAttrs = true;
  strictDeps = true;

  postPatch = ''
    patchShebangs test-onenetd
  '';

  # configure enables the test suite (WITH_TESTS) when it finds python3
  nativeCheckInputs = [ python3 ];
  doCheck = true;

  # Test open sockets on localhost
  __darwinAllowLocalNetworking = true;

  enableParallelBuilding = true;

  meta = {
    description = "Single-server inetd replacement";
    homepage = "https://offog.org/code/onenetd/";
    mainProgram = "onenetd";
    license = with lib.licenses; [ isc ];
    platforms = lib.platforms.unix;
    maintainers = with lib.maintainers; [ castorNova2 ];
  };
})
