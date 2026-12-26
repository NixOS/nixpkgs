{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  zstd,
  hdf5,
  llvmPackages,
  versionCheckHook,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "sz3";
  version = "3.4.0";

  src = fetchFromGitHub {
    owner = "szcompressor";
    repo = "SZ3";
    tag = "v${finalAttrs.version}";
    hash = "sha256-GTSVpVU8fvFwHlWYOX4EIxdTqObuEqnaf8qMdONjltA=";
  };

  strictDeps = true;
  __structuredAttrs = true;

  nativeBuildInputs = [ cmake ];

  buildInputs = [
    zstd
    hdf5
  ]
  ++ lib.optionals stdenv.cc.isClang [ llvmPackages.openmp ];

  cmakeFlags = [
    (lib.cmakeBool "BUILD_SHARED_LIBS" true)
    (lib.cmakeBool "SZ3_USE_BUNDLED_ZSTD" false)
    (lib.cmakeBool "BUILD_H5Z_FILTER" true)
  ];

  doInstallCheck = true;
  nativeInstallCheckInputs = [ versionCheckHook ];
  versionCheckProgramArg = "-v";

  # Round trip the sample file shipped in the source and check the error bound.
  postInstallCheck = ''
    $out/bin/sz3_smoke_test | grep "Smoke test passed"
    $out/bin/sz3 -f -i ../tools/sz3/testfloat_8_8_128.dat -z test.sz -o test.out \
      -3 8 8 128 -M ABS 1e-3 -a | tee sz3.log
    awk '/^Max absolute error = / { found = 1; ok = ($5 <= 1e-3) } END { exit !(found && ok) }' sz3.log
  '';

  meta = {
    description = "Modular error-bounded lossy compression framework for scientific data";
    homepage = "https://github.com/szcompressor/SZ3";
    changelog = "https://github.com/szcompressor/SZ3/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.mkLicense {
      shortName = "sz3";
      fullName = "SZ3 BSD-style license (UChicago Argonne, SF-16-105)";
      url = "https://github.com/szcompressor/SZ3/blob/v${finalAttrs.version}/copyright-and-BSD-license.txt";
      free = true;
      redistributable = true;
    };
    maintainers = with lib.maintainers; [ ayzk ];
    mainProgram = "sz3";
    platforms = lib.platforms.unix;
  };
})
