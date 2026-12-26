{
  lib,
  stdenv,
  fetchFromGitHub,
  versionCheckHook,
  gtest,
  llvmPackages_21,
  meson,
  ninja,
  nixVersions,
  nix-update-script,
  nixf,
  nixt,
  pkg-config,
  testers,
  python3,
  libxml2,
  zlib,
}:

let
  llvmPackages = llvmPackages_21;
  nixComponents = nixVersions.latest.libs;

in
stdenv.mkDerivation (finalAttrs: {
  pname = "nixd";
  version = "2.9.4";

  src = fetchFromGitHub {
    owner = "nix-community";
    repo = "nixd";
    tag = finalAttrs.version;
    hash = "sha256-iBoajmSfgWQ7dJGrL8I2qgK+TsS1lDTnGSTo/qwsfbc=";
  };

  sourceRoot = "${finalAttrs.src.name}/nixd";

  mesonBuildType = "release";

  __structuredAttrs = true;
  strictDeps = true;
  separateDebugInfo = true;

  nativeBuildInputs = [
    meson
    ninja
    python3
    pkg-config
    # Meson can use either llvm-config (which lives in libllvm.dev) or CMake to find LLVM
    # Since finding LLVM via CMake is more fragile, prefer llvm-config
    (lib.getDev llvmPackages.libllvm)
  ];

  # Required when cross compiling to make Meson find llvm-config-native
  preConfigure = lib.optionalString (stdenv.buildPlatform != stdenv.hostPlatform) ''
    export PATH="${lib.getDev llvmPackages.llvm}/bin:$PATH"
  '';

  buildInputs = [
    nixComponents.nix-main
    nixComponents.nix-expr
    nixComponents.nix-cmd
    nixComponents.nix-flake
    nixf
    nixt
    llvmPackages.llvm
    gtest
    libxml2
    zlib
  ];

  disallowedRequisites = [ (lib.getLib llvmPackages.llvm) ];

  # See https://github.com/nix-community/nixd/issues/519
  doCheck = false;

  doInstallCheck = true;
  nativeInstallCheckInputs = [ versionCheckHook ];

  passthru = {
    updateScript = nix-update-script { };
    tests.version = testers.testVersion { package = finalAttrs.finalPackage; };
  };

  meta = {
    description = "Feature-rich Nix language server interoperating with C++ nix";
    homepage = "https://github.com/nix-community/nixd";
    changelog = "https://github.com/nix-community/nixd/releases/tag/${finalAttrs.version}";
    license = lib.licenses.lgpl3Plus;
    maintainers = with lib.maintainers; [
      inclyc
      Ruixi-rebirth
      aleksana
    ];
    mainProgram = "nixd";
    platforms = lib.platforms.unix;
  };
})
