{
  lib,
  stdenv,
  fetchFromGitHub,
  boost,
  catch2_3,
  cmake,
  ninja,
  fmt,
  llvmPackages,
  mimalloc,
  python3,
  tomlplusplus,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "sv-lang";
  version = "12.3";

  __structuredAttrs = true;
  strictDeps = true;

  src = fetchFromGitHub {
    owner = "MikePopoloski";
    repo = "slang";
    tag = "v${finalAttrs.version}";
    hash = "sha256-NX0F7l4ECgtuubnW40kQndPF0nU5Tl5uX6zh3WafDlo=";
  };

  cmakeFlags = [
    # fix for https://github.com/NixOS/nixpkgs/issues/144170
    (lib.cmakeFeature "CMAKE_INSTALL_INCLUDEDIR" "include")
    (lib.cmakeFeature "CMAKE_INSTALL_LIBDIR" "lib")

    (lib.cmakeBool "SLANG_USE_SYSTEM_FMT" true)
    (lib.cmakeBool "SLANG_USE_SYSTEM_BOOST" true)
    (lib.cmakeBool "SLANG_USE_SYSTEM_TOMLPLUSPLUS" true)

    (lib.cmakeBool "SLANG_INCLUDE_TESTS" finalAttrs.finalPackage.doCheck)
  ];

  nativeBuildInputs = [
    cmake
    python3
    ninja
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [
    # needs the wrapped clang-scan-deps to find the C++20 module headers
    llvmPackages.clang-tools
  ];

  buildInputs = [
    boost
    fmt
    mimalloc
    tomlplusplus
    # though only used in tests, cmake will complain its absence when configuring
    catch2_3
  ];

  doCheck = true;

  meta = {
    description = "SystemVerilog compiler and language services";
    homepage = "https://github.com/MikePopoloski/slang";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [
      sharzy
      karstx
    ];
    mainProgram = "slang";
    platforms = lib.platforms.all;
  };
})
