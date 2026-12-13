{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  gtest,
  python3,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "wabt";
  version = "1.0.42";

  src = fetchFromGitHub {
    owner = "WebAssembly";
    repo = "wabt";
    tag = finalAttrs.version;
    hash = "sha256-33XpYt42Jw2xfwBR64jVI3VYVIKD1YjND9SSI6CdkaM=";
    fetchSubmodules = true;
  };

  __structuredAttrs = true;
  strictDeps = true;

  nativeBuildInputs = [ cmake ];

  cmakeFlags = [
    (lib.cmakeBool "BUILD_TESTS" finalAttrs.finalPackage.doCheck)
    (lib.cmakeBool "BUILD_LIBWASM" finalAttrs.finalPackage.doCheck)
    (lib.cmakeBool "USE_SYSTEM_GTEST" true)
  ];

  preConfigure = lib.optionalString finalAttrs.finalPackage.doCheck ''
    cmakeFlagsArray+=("-DWABT_RUN_TESTS_ARGS=-j$NIX_BUILD_CORES")
  '';

  # The C API tests require libwasm, which is always built as a shared library.
  doCheck = !stdenv.hostPlatform.isStatic;
  nativeCheckInputs = [ python3 ];
  checkInputs = [ gtest ];

  meta = {
    description = "WebAssembly Binary Toolkit";
    longDescription = ''
      WABT is a suite of tools for WebAssembly. It can translate between
      the text and binary formats, validate and interpret modules, inspect
      binaries, and convert WebAssembly to C.

      The tools are designed for integration into other toolchains and aim
      to preserve every instruction when converting a module from binary
      to text and back.
    '';
    homepage = "https://github.com/WebAssembly/wabt";
    changelog = "https://github.com/WebAssembly/wabt/releases/tag/${finalAttrs.version}";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ iamanaws ];
    platforms = lib.platforms.unix;
  };
})
