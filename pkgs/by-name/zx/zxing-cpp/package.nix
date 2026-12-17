{
  lib,
  cmake,
  fetchFromGitHub,
  nix-update-script,
  stdenv,
  libzint,
  pkg-config,
  stb,

  # for passthru.tests
  gst_all_1,
  kdePackages,
  python3,
  testers,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "zxing-cpp";
  version = "3.1.1";

  src = fetchFromGitHub {
    owner = "zxing-cpp";
    repo = "zxing-cpp";
    tag = "v${finalAttrs.version}";
    hash = "sha256-dCqn2qYQGHY/nmwwkgd4uGoKp0YeQxWiHpS0Hhsm+UE=";
  };

  strictDeps = true;

  nativeBuildInputs = [
    cmake
    pkg-config
  ];

  buildInputs = [
    libzint
    stb
  ];

  outputs = [
    "bin"
    "lib"
    "dev"
    "out"
  ];

  cmakeFlags = [
    (lib.cmakeBool "ZXING_BLACKBOX_TESTS" false)
    (lib.cmakeFeature "ZXING_DEPENDENCIES" "LOCAL")
    (lib.cmakeBool "ZXING_EXAMPLES" true)
    (lib.cmakeBool "ZXING_USE_BUNDLED_ZINT" false)
    (lib.cmakeFeature "ZXING_WRITERS" "BOTH")
  ];

  postFixup = ''
    substituteInPlace $dev/lib/cmake/ZXing/ZXingTargets.cmake \
      --replace-fail "\''${_IMPORT_PREFIX}/include" "$dev/include"
  '';

  passthru = {
    tests = {
      inherit (gst_all_1) gst-plugins-bad;
      inherit (kdePackages) prison;
      inherit (python3.pkgs) zxing-cpp;
      pkg-config = testers.hasPkgConfigModules {
        package = finalAttrs.finalPackage;
      };
      cmake-config = testers.hasCmakeConfigModules {
        package = finalAttrs.finalPackage;
      };
    };
    updateScript = nix-update-script {
      extraArgs = [ "--use-github-releases" ];
    };
  };

  __structuredAttrs = true;

  meta = {
    homepage = "https://github.com/zxing-cpp/zxing-cpp";
    changelog = "https://github.com/zxing-cpp/zxing-cpp/releases/tag/${finalAttrs.src.rev}";
    description = "C++ port of zxing (a Java barcode image processing library)";
    longDescription = ''
      ZXing-C++ ("zebra crossing") is an open-source, multi-format 1D/2D barcode
      image processing library implemented in C++.

      It was originally ported from the Java ZXing Library but has been
      developed further and now includes many improvements in terms of quality
      and performance. It can both read and write barcodes in a number of
      formats.
    '';
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [
      lukegb
      qweered
    ];
    platforms = lib.platforms.unix;
    pkgConfigModules = [ "zxing" ];
    cmakeConfigModules = [ "ZXing" ];
  };
})
