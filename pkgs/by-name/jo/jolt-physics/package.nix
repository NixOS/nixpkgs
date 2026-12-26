{
  lib,
  apple-sdk_15,
  cmake,
  fetchFromGitHub,
  nix-update-script,
  stdenv,
}:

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

  cmakeFlags = lib.optionals stdenv.hostPlatform.isDarwin [
    # Samples and JoltViewer pull in TestFramework, whose shaders need Apple's
    # `metal` compiler on Darwin, which is not available in nixpkgs. These are
    # supported upstream by using the `metal` compiler from an Xcode install.
    (lib.cmakeBool "TARGET_SAMPLES" false)
    (lib.cmakeBool "TARGET_VIEWER" false)
    (lib.cmakeBool "TARGET_UNIT_TESTS" false)
    (lib.cmakeBool "TARGET_HELLO_WORLD" false)
    (lib.cmakeBool "TARGET_PERFORMANCE_TEST" false)
  ];

  nativeBuildInputs = [
    cmake
  ];

  buildInputs = lib.optionals stdenv.hostPlatform.isDarwin [
    # JoltPhysics builds with `metal` shader support on Darwin and uses features
    # from SDK 15 that are not supported by older SDK versions.
    apple-sdk_15
  ];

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
