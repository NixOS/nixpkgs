{
  lib,
  stdenv,
  fetchFromGitHub,
  rustPlatform,
  cargo,
  rustc,
  nix-update-script,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "liblhdcv5";
  version = "0.1.1";

  src = fetchFromGitHub {
    owner = "DBeidachazi";
    repo = "liblhdcv5";
    tag = "v${finalAttrs.version}";
    hash = "sha256-/QxxscRrm6aFB8PZPtwkrXzoQn51lJXcp7fA4UCtjso=";
  };

  cargoRoot = "aosp";
  cargoDeps = rustPlatform.fetchCargoVendor {
    inherit (finalAttrs) src cargoRoot;
    hash = "sha256-vnNZ6gTW5zWEPpegBEu/8Jt1edZKJ/PhPT0XI664Ub8=";
  };

  nativeBuildInputs = [
    cargo
    rustc
    rustPlatform.cargoSetupHook
  ];

  makeFlags = [ "PREFIX=${placeholder "out"}" ];

  strictDeps = true;
  __structuredAttrs = true;

  enableParallelBuilding = true;

  passthru.updateScript = nix-update-script { extraArgs = [ "--use-github-releases" ]; };

  meta = {
    description = "AOSP LHDC v5 Bluetooth encoder library for Linux";
    homepage = "https://github.com/DBeidachazi/liblhdcv5";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ ccicnce113424 ];
    platforms = lib.platforms.linux;
  };
})
