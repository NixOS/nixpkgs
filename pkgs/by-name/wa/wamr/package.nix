{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  nix-update-script,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "wamr";
  version = "2.4.6";

  src = fetchFromGitHub {
    owner = "wasm-micro-runtime";
    repo = "wasm-micro-runtime";
    tag = "WAMR-${finalAttrs.version}";
    hash = "sha256-Lsa7P8QQVWB08UFIidPIsmaXZOtnDxE3C2MzW73Rwtg=";
  };

  nativeBuildInputs = [ cmake ];

  cmakeFlags = [
    "-DWAMR_BUILD_SIMD=0"
    (lib.cmakeBool "BUILD_SHARED_LIBS" (!stdenv.hostPlatform.isStatic))
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [
    "-DCMAKE_OSX_DEPLOYMENT_TARGET=${stdenv.hostPlatform.darwinSdkVersion}"
  ];

  postPatch =
    let
      # Can't use `sourceRoot` because we need the entire
      # source tree to be writable, as the CMake scripts
      # write to it.
      sourceDir =
        let
          platform =
            if stdenv.hostPlatform.isLinux then
              "linux"
            else if stdenv.hostPlatform.isDarwin then
              "darwin"
            else
              throw "unsupported platform";
        in
        "product-mini/platforms/${platform}";
    in
    ''
      cd ${sourceDir}
    '';

  passthru.updateScript = nix-update-script {
    extraArgs = [
      "--version-regex"
      "^WAMR-(\\d+\\.\\d+\\.\\d+)$"
    ];
  };

  meta = {
    description = "WebAssembly Micro Runtime";
    homepage = "https://github.com/wasm-micro-runtime/wasm-micro-runtime";
    license = lib.licenses.asl20;
    mainProgram = "iwasm";
    maintainers = with lib.maintainers; [ ereslibre ];
    platforms = lib.platforms.unix;
  };
})
