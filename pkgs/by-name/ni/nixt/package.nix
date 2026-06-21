{
  lib,
  stdenv,
  fetchFromGitHub,
  gtest,
  meson,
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
  pname = "nixt";
  version = "2.9.4";

  src = fetchFromGitHub {
    owner = "nix-community";
    repo = "nixd";
    tag = finalAttrs.version;
    hash = "sha256-iBoajmSfgWQ7dJGrL8I2qgK+TsS1lDTnGSTo/qwsfbc=";
  };

  sourceRoot = "${finalAttrs.src.name}/libnixt";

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
  ];

  buildInputs = [
    nixComponents.nix-main
    nixComponents.nix-expr
    nixComponents.nix-cmd
    nixComponents.nix-flake
    gtest
  ];

  passthru.tests.pkg-config = testers.testMetaPkgConfig finalAttrs.finalPackage;

  meta = {
    description = "Supporting library that wraps C++ nix";
    homepage = "https://github.com/nix-community/nixd";
    changelog = "https://github.com/nix-community/nixd/releases/tag/${finalAttrs.version}";
    license = lib.licenses.lgpl3Plus;
    maintainers = with lib.maintainers; [
      inclyc
      Ruixi-rebirth
      aleksana
    ];
    pkgConfigModules = [ "nixt" ];
    platforms = lib.platforms.unix;
  };
})
