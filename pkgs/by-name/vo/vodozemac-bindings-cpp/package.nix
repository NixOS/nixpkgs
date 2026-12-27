{
  lib,
  stdenv,
  fetchgit,
  cargo,
  perl,
  rustPlatform,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "vodozemac-bindings-cpp";
  version = "1.0.0";

  src = fetchgit {
    url = "https://iron.lily-is.land/diffusion/VB/vodozemac-bindings.git";
    tag = "v${finalAttrs.version}";
    hash = "sha256-UZgao4FZ8CAKYwtS5bMRakj4HQTrTXLmpLDhqfM695I=";
  };

  cargoDeps = rustPlatform.fetchCargoVendor {
    inherit (finalAttrs) pname version src;
    hash = "sha256-ljT/3OGmppX15OPpDhMlNNLJ9HkKyzY9Zmmd7qDC04E=";
  };

  makeFlags = [
    "-C"
    "cpp"
    "PREFIX=${placeholder "out"}"
  ];

  nativeBuildInputs = [
    cargo
    perl
    rustPlatform.cargoSetupHook
  ];

  meta = {
    description = "C++ bindings for the vodozemac cryptographic library.";
    homepage = "https://iron.lily-is.land/diffusion/VB/";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ fgaz ];
    platforms = lib.platforms.all;
  };
})
