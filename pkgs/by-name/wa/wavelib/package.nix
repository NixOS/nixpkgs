{
  stdenv,
  lib,
  fetchFromGitHub,
  cmake,
}:

stdenv.mkDerivation {
  pname = "wavelib";
  version = "0-unstable-2026-12-22";

  src = fetchFromGitHub {
    owner = "rafat";
    repo = "wavelib";
    rev = "47adc9d8606d537b5e79da198dd9319f876d0147";
    hash = "sha256-y8dvpObX2Z65PrPTuF4aGZvDO1MS6uWHp01HvCV+P/s=";
  };

  nativeBuildInputs = [ cmake ];

  doCheck = stdenv.buildPlatform.canExecute stdenv.hostPlatform;
  checkPhase = ''
    runHook preCheck
    Bin/Release/wavelibLibTests
    runHook postCheck
  '';

  # Don't install the test binary
  postInstall = ''
    rm -r $out/bin
  '';

  meta = {
    description = "C Implementation of Discrete Wavelet Transform (DWT,SWT and MODWT)";
    homepage = "https://github.com/rafat/wavelib";
    license = lib.licenses.bsd3;
    platforms = lib.platforms.all;
    maintainers = with lib.maintainers; [ rowanG077 ];
  };
}
