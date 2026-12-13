{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  gtest,
  which,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "genmap";
  version = "1.3.0";

  src = fetchFromGitHub {
    owner = "cpockrandt";
    repo = "genmap";
    rev = "genmap-v${finalAttrs.version}";
    fetchSubmodules = true;
    hash = "sha256-7sIKBRMNzyCrZ/c2nXkknb6a5YsXe6DRE2IFhp6AviY=";
  };

  strictDeps = true;
  __structuredAttrs = true;

  nativeBuildInputs = [ cmake ];

  doCheck = true;
  patches = [ ./gtest.patch ];
  checkInputs = [ gtest ];
  nativeCheckInputs = [ which ];
  preCheck = "make genmap_algo_test";

  # disable benchmarks
  preConfigure = ''
    echo > benchmarks/CMakeLists.txt
  '';

  postPatch = ''
    substituteInPlace CMakeLists.txt \
      --replace-fail "cmake_minimum_required (VERSION 3.0.0)" "cmake_minimum_required(VERSION 3.10)"
  '';

  meta = {
    description = "Ultra-fast computation of genome mappability";
    mainProgram = "genmap";
    license = lib.licenses.bsd3;
    homepage = "https://github.com/cpockrandt/genmap";
    maintainers = with lib.maintainers; [ jbedo ];
    platforms = lib.platforms.unix;
    broken = stdenv.hostPlatform.isDarwin;
  };
})
