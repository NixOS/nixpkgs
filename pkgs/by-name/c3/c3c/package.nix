{
  llvmPackages,
  lib,
  fetchFromGitHub,
  cmake,
  python3,
  curl,
  libxml2,
  libffi,
  xar,
  apple-sdk,
  linkFarm,
  versionCheckHook,
  rev ? "unknown",
  debug ? false,
  checks ? true,
}:
let
  inherit (lib.strings) optionalString;
in
llvmPackages.stdenv.mkDerivation (finalAttrs: {

  pname = "c3c${optionalString debug "-debug"}";
  version = "0.8.7";

  src = fetchFromGitHub {
    owner = "c3lang";
    repo = "c3c";
    tag = "v${finalAttrs.version}";
    hash = "sha256-20YS9AWfrqSvWpmZ8i8FOvoLolYwbfDcae2LbJsVwSM=";
  };

  cmakeBuildType = if debug then "Debug" else "Release";

  postPatch = ''
    substituteInPlace git_hash.cmake \
      --replace-fail "\''${GIT_HASH}" "${rev}"
    substituteInPlace CMakeLists.txt \
      --replace-fail "-Werror" ""
  '';

  nativeBuildInputs = [ cmake ];
  cmakeFlags = [
    "-DC3_ENABLE_CLANGD_LSP=${if debug then "ON" else "OFF"}"
    "-DC3_LLD_DIR=${llvmPackages.lld.lib}/lib"
    "-DLLVM_CRT_LIBRARY_DIR=${llvmPackages.compiler-rt}/lib/darwin"
  ];

  buildInputs = [
    llvmPackages.llvm
    llvmPackages.lld
    llvmPackages.compiler-rt
    curl
    libxml2
    libffi
  ]
  ++ lib.optionals llvmPackages.stdenv.hostPlatform.isDarwin [ xar ];

  nativeCheckInputs = [ python3 ];

  # c3c looks for a macOS SDK in Xcode or the Command Line Tools, which the
  # build sandbox hides, and then in $XDG_CACHE_HOME/c3/MacOSX.sdk
  env = lib.optionalAttrs llvmPackages.stdenv.hostPlatform.isDarwin {
    XDG_CACHE_HOME = linkFarm "c3c-sdk-cache" { "c3/MacOSX.sdk" = apple-sdk.sdkroot; };
  };

  doCheck =
    lib.elem llvmPackages.stdenv.system [
      "x86_64-linux"
      "aarch64-darwin"
    ]
    && checks;

  checkPhase = ''
    runHook preCheck
    ( cd ../resources/testproject; ../../build/c3c build --trust=full )
    ( cd ../test; ../build/c3c compile-run -O1 src/test_suite_runner.c3 -- ../build/c3c test_suite )
    runHook postCheck
  '';

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;

  meta = {
    description = "Compiler for the C3 language";
    homepage = "https://github.com/c3lang/c3c";
    license = lib.licenses.lgpl3Only;
    maintainers = with lib.maintainers; [
      hucancode
      anas
    ];
    platforms = lib.platforms.all;
    mainProgram = "c3c";
  };
})
