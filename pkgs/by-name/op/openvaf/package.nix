{
  lib,
  rustPlatform,
  fetchFromGitHub,
  nix-update-script,
  llvmPackages_22,
  writableTmpDirAsHomeHook,
}:

let
  llvmPackages = llvmPackages_22;
in
rustPlatform.buildRustPackage.override { inherit (llvmPackages) stdenv; } (finalAttrs: {
  pname = "openvaf";
  version = "24.0.3";
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "OpenVAF";
    repo = "OpenVAF-Reloaded";
    rev = "v${finalAttrs.version}mob";
    hash = "sha256-LA2qzz7Vuk1h/beqnvpyiJ4TOG8PQnd4sNbEi/VGTPY=";
  };

  cargoHash = "sha256-YTNeQygrwyyqawvqWUNKeHS4qX2HKoy36spVNSeDe0w=";

  nativeBuildInputs = [
    llvmPackages.llvm
  ];

  buildFeatures = [
    "llvm${lib.versions.major llvmPackages.llvm.version}"
  ];

  cargoBuildFlags = [
    "--package"
    "openvaf-driver"
  ];

  cargoTestFlags = [
    "--package"
    "openvaf-driver"
  ];

  nativeCheckInputs = [
    writableTmpDirAsHomeHook
  ];

  # This is required or else nothing will build
  hardeningDisable = [
    "pic"
    "zerocallusedregs"
  ];

  passthru.updateScript = nix-update-script {
    extraArgs = [
      "--version-regex"
      "^v([0-9.]+)mob$"
    ];
  };

  meta = {
    description = "Verilog-A compiler";
    homepage = "https://github.com/OpenVAF/OpenVAF-Reloaded";
    changelog = "https://github.com/OpenVAF/OpenVAF-Reloaded/releases/tag/v${finalAttrs.version}mob";
    mainProgram = "openvaf-r";
    license = lib.licenses.gpl3Plus;
    maintainers = with lib.maintainers; [ eljamm ];
    teams = with lib.teams; [ ngi ];
  };
})
