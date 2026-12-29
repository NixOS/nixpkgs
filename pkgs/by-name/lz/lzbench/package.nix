{
  lib,
  stdenv,
  fetchFromGitHub,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "lzbench";
  version = "2.5";

  src = fetchFromGitHub {
    owner = "inikep";
    repo = "lzbench";
    rev = "v${finalAttrs.version}";
    sha256 = "sha256-7I1glnfXiNkCW1D5Fs7w53dlYDX804/dWnOhsLB3RmM=";
  };

  enableParallelBuilding = true;

  installPhase = ''
    mkdir -p $out/bin
    cp lzbench $out/bin
  '';

  meta = {
    inherit (finalAttrs.src.meta) homepage;
    description = "In-memory benchmark of open-source LZ77/LZSS/LZMA compressors";
    license = with lib.licenses; [
      gpl2Only
      gpl3Only
    ];
    platforms = lib.platforms.all;
    maintainers = with lib.maintainers; [ videl ];
    mainProgram = "lzbench";
  };
})
