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
  version = "0.2.1";

  src = fetchFromGitHub {
    owner = "DBeidachazi";
    repo = "liblhdcv5";
    tag = "v${finalAttrs.version}";
    hash = "sha256-P4yq8O6ZQnFlQ0YxMIOqArr6if7JzO8uQyDGMhmA8xw=";
  };

  cargoDeps = rustPlatform.fetchCargoVendor {
    inherit (finalAttrs) pname version src;
    hash = "sha256-vnNZ6gTW5zWEPpegBEu/8Jt1edZKJ/PhPT0XI664Ub8=";
  };

  outputs = [
    "out"
    "dev"
    "doc"
  ];

  nativeBuildInputs = [
    cargo
    rustc
    rustPlatform.cargoSetupHook
  ];

  makeFlags = [
    "PREFIX=${placeholder "out"}"
    "INCLUDEDIR=${placeholder "dev"}/include"
  ];

  strictDeps = true;
  __structuredAttrs = true;

  enableParallelBuilding = true;

  passthru.updateScript = nix-update-script { extraArgs = [ "--use-github-releases" ]; };

  meta = {
    description = "AOSP LHDC v5 Bluetooth encoder library for Linux";
    homepage = "https://github.com/DBeidachazi/liblhdcv5";
    license =
      with lib.licenses;
      AND [
        asl20
        bsd3
        mit
        unicode-30
      ];
    maintainers = with lib.maintainers; [ ccicnce113424 ];
    platforms = lib.platforms.linux;
  };
})
