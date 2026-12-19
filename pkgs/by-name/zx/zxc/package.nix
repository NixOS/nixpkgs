{
  lib,
  stdenv,
  cmake,
  ninja,
  pkg-config,
  makeWrapper,
  less,
  gnugrep,
  bash,
  fetchFromGitHub,
  nix-update-script,
  testers,
}:
stdenv.mkDerivation (finalAttrs: {
  pname = "zxc";
  version = "1.1.0";
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "hellobertrand";
    repo = "zxc";
    rev = "v${finalAttrs.version}";
    hash = "sha256-JNYs9sk+aTZO0j0S7Jqu8ITslJmSLrLF1Wc7PCleC28=";
  };

  strictDeps = true;

  nativeBuildInputs = [
    cmake
    ninja
    pkg-config
    makeWrapper
  ];

  cmakeFlags = [
    "-DBUILD_SHARED_LIBS=ON"
    "-DZXC_NATIVE_ARCH=OFF"
    "-DZXC_INSTALL=ON"
  ];

  # zxcless / zxcgrep resolve less, grep, sh and zxc vía PATH.
  postInstall = lib.optionalString (!stdenv.hostPlatform.isWindows) ''
    for prog in zxcless zxcgrep; do
      wrapProgram "$out/bin/$prog" \
       --prefix PATH : ${
         lib.makeBinPath [
           less
           gnugrep
           bash
         ]
       }:$out/bin
    done
  '';

  doCheck = true;

  outputs = [
    "out"
    "dev"
    "man"
  ];

  passthru = {
    tests.pkg-config = testers.hasPkgConfigModules { package = finalAttrs.finalPackage; };
    updateScript = nix-update-script { };
  };

  meta = with lib; {
    description = "Lossless compression C library built for ultra-fast decode (faster than LZ4 at better ratios)";
    homepage = "https://github.com/hellobertrand/zxc";
    changelog = "https://github.com/hellobertrand/zxc/releases/tag/v${finalAttrs.version}";
    license = licenses.bsd3;
    platforms = platforms.all;
    maintainers = with maintainers; [ _0x7A6B2E63 ];
    mainProgram = "zxc";
    pkgConfigModules = [ "libzxc" ];
  };
})
