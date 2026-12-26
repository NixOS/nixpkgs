{
  cmake,
  fetchFromGitHub,
  lib,
  nix-update-script,
  pkg-config,
  stdenv,
  testers,
  fast-float,
  python3,
  simdutf,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "igname";
  version = "0.1.1";

  strictDeps = true;
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "nodejs";
    repo = "igname";
    tag = "v${finalAttrs.version}";
    hash = "sha256-ZIggZZY5cZ3Z4oSMyyTRBMkrLOjkI3d6l6v0qDZGHQk=";
  };

  outputs = [
    "out"
    "dev"
  ];

  nativeBuildInputs = [
    cmake
    pkg-config
  ];

  buildInputs = [
    fast-float
    simdutf
  ];

  cmakeFlags = [
    (lib.cmakeBool "BUILD_SHARED_LIBS" (!stdenv.hostPlatform.isStatic))
  ]
  ++ lib.optional finalAttrs.finalPackage.doCheck (
    lib.cmakeFeature "IGNAME_YAML_TEST_SUITE_DIR" "${fetchFromGitHub {
      owner = "yaml";
      repo = "yaml-test-suite";
      tag = "data-2022-01-17";
      hash = "sha256-zXJy/dvbxkR47gWcfD4iN8mdr2gGR/L37KbcdYy3rAM=";
    }}"
  );

  doCheck = true;
  nativeCheckInputs = [ python3 ];

  passthru = {
    updateScript = nix-update-script { };
    tests.pkg-config = testers.hasPkgConfigModules {
      package = finalAttrs.finalPackage;
    };
  };

  meta = {
    homepage = "https://github.com/nodejs/igname";
    changelog = "https://github.com/nodejs/igname/releases/tag/v${finalAttrs.version}";
    description = "A fast native, event-stream yaml parser";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ aduh95 ];
    pkgConfigModules = [ "igname" ];
    platforms = lib.platforms.unix;
  };
})
