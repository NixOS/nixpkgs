{
  lib,
  stdenv,
  fetchFromGitHub,
  gtest,
  meson,
  mesonEmulatorHook,
  ninja,
  nixVersions,
  pkg-config,
  python3,
  testers,
}:

let
  nixComponents = nixVersions.latest.libs;
in
stdenv.mkDerivation (finalAttrs: {
  pname = "nixf";
  version = "2.9.4";

  src = fetchFromGitHub {
    owner = "nix-community";
    repo = "nixd";
    tag = finalAttrs.version;
    hash = "sha256-iBoajmSfgWQ7dJGrL8I2qgK+TsS1lDTnGSTo/qwsfbc=";
  };

  sourceRoot = "${finalAttrs.src.name}/libnixf";

  outputs = [
    "out"
    "dev"
  ];

  mesonBuildType = "release";

  __structuredAttrs = true;
  strictDeps = true;
  separateDebugInfo = true;

  doCheck = true;

  nativeBuildInputs = [
    meson
    ninja
    python3
    pkg-config
  ]
  ++ lib.optionals (!stdenv.buildPlatform.canExecute stdenv.hostPlatform) [
    mesonEmulatorHook
  ];

  buildInputs = [
    nixComponents.nix-expr
    gtest
  ];

  passthru.tests.pkg-config = testers.testMetaPkgConfig finalAttrs.finalPackage;

  meta = {
    description = "Nix language frontend, parser & semantic analysis";
    homepage = "https://github.com/nix-community/nixd";
    changelog = "https://github.com/nix-community/nixd/releases/tag/${finalAttrs.version}";
    license = lib.licenses.lgpl3Plus;
    maintainers = with lib.maintainers; [
      inclyc
      Ruixi-rebirth
      aleksana
    ];
    mainProgram = "nixf-tidy";
    pkgConfigModules = [ "nixf" ];
    platforms = lib.platforms.unix;
  };
})
