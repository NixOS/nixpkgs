{
  lib,
  stdenv,
  fetchFromGitHub,
  rustPlatform,
  cargo,
  cargo-c,
  rust-cbindgen,
  pkg-config,
  cunit,
  debug ? false,
}:
stdenv.mkDerivation {
  pname = "libigvm";
  version = "0.5.0";
  __structuredAttrs = true;
  strictDeps = true;
  src = fetchFromGitHub {
    owner = "microsoft";
    repo = "igvm";
    tag = "igvm-v0.5.0";
    hash = "sha256-2kLYCVtdv1w8vfkv+q7+FcFgN070Na9/F7jVdyamqnU=";
  };
  cargoDeps = rustPlatform.importCargoLock {
    # from the main branch, v0.5.0 doesn't have the lock file yet
    lockFile = ./Cargo.lock;
  };
  nativeBuildInputs = [
    rustPlatform.cargoSetupHook
    cargo
    cargo-c
    rust-cbindgen
    pkg-config
  ];
  buildInputs = [ cunit ];
  postPatch = ''
    ln -s ${./Cargo.lock} Cargo.lock
    patchShebangs --build igvm_c/scripts
  '';
  makeFlags = [
    "-C"
    "igvm_c"
  ]
  ++ lib.optionals (!debug) [
    "RELEASE=1"
    "EXTRA_PARAMS=--profile release"
    # the Makefile defaults to -O0 when not set
    "CFLAGS="
  ];
  buildFlags = [ "build" ];
  doCheck = true;
  checkTarget = "test";
  preBuild = ''
    makeFlagsArray+=(PREFIX="$out")
  '';

  meta = {
    description = "IGVM C API";
    homepage = "https://github.com/microsoft/igvm";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ DDoSolitary ];
    platforms = lib.platforms.all;
  };
}
