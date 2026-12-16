{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  python3,
  llvmPackages,
  nix-update-script,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "luau";
  version = "0.750";

  src = fetchFromGitHub {
    owner = "luau-lang";
    repo = "luau";
    tag = finalAttrs.version;
    hash = "sha256-hs54BKP9SYs/04QJNlaHGBx88kpLeWCY74eZF+phBLA=";
  };

  __structuredAttrs = true;
  strictDeps = true;

  nativeBuildInputs = [ cmake ];

  buildInputs = lib.optionals stdenv.cc.isClang [ llvmPackages.libunwind ];

  # Python required by Cmake at configure time for Luau.GoldenTest
  # https://github.com/luau-lang/luau/blob/0.750/CMakeLists.txt#L342-L362
  nativeCheckInputs = [ python3 ];

  cmakeFlags = [
    (lib.cmakeBool "LUAU_BUILD_TESTS" finalAttrs.finalPackage.doCheck)
  ];

  installPhase = ''
    runHook preInstall

    install -Dm755 -t $out/bin luau luau-analyze luau-compile

    runHook postInstall
  '';

  doCheck = true;

  checkPhase = ''
    runHook preCheck

    ./Luau.UnitTest
    ./Luau.Conformance
    ./Luau.CLI.Test
    ./Luau.PropTest
    cmake --build . -t Luau.GoldenTest

    runHook postCheck
  '';

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Fast, small, safe, gradually typed embeddable scripting language derived from Lua";
    homepage = "https://luau-lang.org/";
    changelog = "https://github.com/luau-lang/luau/releases/tag/${finalAttrs.version}";
    license = lib.licenses.mit;
    platforms = lib.platforms.all;
    maintainers = with lib.maintainers; [
      prince213
      HeitorAugustoLN
      jerryx77
    ];
    mainProgram = "luau";
  };
})
