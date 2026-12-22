{
  lib,
  buildPythonPackage,
  fetchPypi,
  pkg-config,
  rustPlatform,
  zstd,
}:

buildPythonPackage (finalAttrs: {
  pname = "keeper-pam-webrtc-rs";
  version = "2.2.14";
  pyproject = true;

  # no public source repository
  src = fetchPypi {
    pname = "keeper_pam_webrtc_rs";
    inherit (finalAttrs) version;
    hash = "sha256-DRNlEPNFKnsuNwW/sG/rxbdMRGIQJB3JEQsmm146k+g=";
  };

  cargoDeps = rustPlatform.fetchCargoVendor {
    inherit (finalAttrs) pname version src;
    hash = "sha256-Yzi/M5QzXaAMh/WXr9SRNJHnjBxVu/Ygir/x3IHH5mk=";
  };

  buildInputs = [ zstd ];

  env.ZSTD_SYS_USE_PKG_CONFIG = true;

  build-system = [
    pkg-config
    rustPlatform.cargoSetupHook
    rustPlatform.maturinBuildHook
  ];

  pythonImportsCheck = [ "keeper_pam_webrtc_rs" ];

  meta = {
    description = "WebRTC-based secure tunneling for Keeper PAM";
    homepage = "https://pypi.org/project/keeper-pam-webrtc-rs/";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ delafthi ];
  };
})
