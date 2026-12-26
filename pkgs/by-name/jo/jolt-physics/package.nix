{
  lib,
  apple-sdk_15,
  cmake,
  darwin,
  directx-shader-compiler,
  fetchFromGitHub,
  nix-update-script,
  spirv-cross,
  stdenv,
  withMetal ? false,
  xcode ? darwin.xcode,
}:

let
  metalBin = "${xcode}/Contents/Developer/Toolchains/XcodeDefault.xctoolchain/usr/bin";
in
stdenv.mkDerivation (finalAttrs: {
  pname = "jolt-physics";
  version = "5.6.0";
  __structuredAttrs = true;
  strictDeps = true;

  src = fetchFromGitHub {
    owner = "jrouwe";
    repo = "JoltPhysics";
    tag = "v${finalAttrs.version}";
    hash = "sha256-igPNGwYtXjR2BXKD20/uzfn7x7JwBdbVjMQIk957+TU=";
  };

  cmakeDir = "../Build";
  cmakeBuildDir = "builddir"; # avoid case-insensitive conflict with ./Build

  nativeBuildInputs = [
    cmake
  ]
  ++ lib.optionals withMetal [
    # Jolt translates HLSL compute shaders to Metal via SPIR-V.
    directx-shader-compiler
    spirv-cross
  ];

  # The default macOS SDK in nixpkgs (14.4) lacks MTLPipelineOptionBindingInfo.
  buildInputs = lib.optional withMetal apple-sdk_15;

  # Metal requires Apple's proprietary shader compiler,
  # which is only available through a manually downloaded Xcode.
  cmakeFlags = lib.optionals stdenv.hostPlatform.isDarwin (
    [
      (lib.cmakeBool "JPH_USE_MTL" withMetal)
    ]
    # Without Metal, UnitTests needs an explicit CoreFoundation link for CFBundle.
    ++ lib.optional (!withMetal) (lib.cmakeFeature "CMAKE_EXE_LINKER_FLAGS" "-framework CoreFoundation")
    ++ lib.optionals withMetal [
      # Enabling Metal also enables Samples and JoltViewer,
      # which require additional shader compilation via xcrun.
      (lib.cmakeBool "TARGET_SAMPLES" false)
      (lib.cmakeBool "TARGET_VIEWER" false)
    ]
  );

  ${if withMetal then "postPatch" else null} = ''
    substituteInPlace Jolt/Jolt.cmake \
      --replace-fail 'xcrun -sdk ''${METAL_SDK_TARGET} metal -c' "${metalBin}/metal -isysroot $SDKROOT -c" \
      --replace-fail 'xcrun -sdk ''${METAL_SDK_TARGET} metallib' "${metalBin}/metallib"
  '';

  ${if withMetal then "postInstall" else null} = ''
    test -s "$out/share/Jolt/Shaders/Jolt.metallib"
    # Restore the original CMake file to avoid retaining Xcode and the SDK
    # in the runtime closure.
    cp "${finalAttrs.src}/Jolt/Jolt.cmake" "$out/include/Jolt/Jolt.cmake"
  '';

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "A multi core friendly rigid body physics and collision detection library.";
    homepage = "https://github.com/jrouwe/JoltPhysics";
    changelog = "https://github.com/jrouwe/JoltPhysics/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ amarshall ];
    platforms = lib.platforms.unix;
  };
})
