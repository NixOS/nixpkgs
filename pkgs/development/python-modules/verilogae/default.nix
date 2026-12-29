{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  nix-update-script,
  setuptools-rust,
  rustPlatform,
  cargo,
  rustc,
  pkg-config,
  llvmPackages_22,
  libxml2,
  ncurses,
  zlib,
}:
let
  # pin to llvmPackages_22 because it errors with 23, https://hydra.nixos.org/build/358330535/log
  llvmPackages = llvmPackages_22;
in
buildPythonPackage.override { stdenv = llvmPackages.stdenv; } rec {
  pname = "verilogae";
  version = "24.0.2mob-unstable-2026-12-02";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "OpenVAF";
    repo = "OpenVAF-Reloaded";
    rev = "de3a3905fcbe591dc413b42909b1010cb68b40ec";
    hash = "sha256-GddwNLHpP5i9ftmObtutmw1/JvGjmyQtqRbPFHRfRtI=";
  };

  # upstream's ./configure is an LLVM auto-detection script, not autotools
  dontConfigure = true;

  postPatch = ''
    substituteInPlace openvaf/osdi/build.rs \
      --replace-fail "-fPIC" ""

    # upstream no longer defaults to an LLVM version; select the one we build with
    substituteInPlace setup.py \
      --replace-fail "binding=Binding.NoBinding," \
        'binding=Binding.NoBinding, features=["llvm${lib.versions.major llvmPackages.llvm.version}"],'
  '';

  cargoDeps = rustPlatform.fetchCargoVendor {
    inherit pname version src;
    hash = "sha256-V9dM3kWBSr1p5JS2W1E3trvGcSlxffK7rv4XK5ZMFaU=";
  };

  nativeBuildInputs = [
    setuptools-rust
    rustPlatform.cargoSetupHook
    rustPlatform.bindgenHook
    cargo
    rustc
    pkg-config
    llvmPackages.llvm
  ];

  buildInputs = [
    libxml2.dev
    llvmPackages.libclang
    ncurses
    zlib
  ];

  cargoBuildType = "release";

  pythonImportsCheck = [ "verilogae" ];

  hardeningDisable = [ "pic" ];

  passthru.updateScript = nix-update-script {
    extraArgs = [ "--version=branch" ];
  };

  meta = {
    description = "Verilog-A tool useful for compact model parameter extraction";
    homepage = "https://man.sr.ht/~dspom/openvaf_doc/verilogae/";
    downloadPage = "https://github.com/OpenVAF/OpenVAF-Reloaded";
    license = lib.licenses.gpl3Only;
    maintainers = with lib.maintainers; [
      jasonodoom
      jleightcap
    ];
    platforms = lib.platforms.unix;
    sourceProvenance = [ lib.sourceTypes.binaryBytecode ];
  };
}
