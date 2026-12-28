{
  lib,
  rustPlatform,
  fetchFromGitHub,
  cacert,
  pkg-config,
  dbus,
  openssl,
  aws-lc,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "mprisence";
  version = "1.10.1";

  src = fetchFromGitHub {
    owner = "lazykern";
    repo = "mprisence";
    tag = "v${finalAttrs.version}";
    hash = "sha256-M3HI5v9vjhpQTsjI/BcsZj/yBFa2TFOP9tQ8HG8499s=";
  };

  cargoHash = "sha256-C6OzRbiZSTyC9F72BsEAItcpv8k3LreCi6OaI7clhg8=";

  # Required for some of the tests
  __darwinAllowLocalNetworking = true;
  nativeCheckInputs = [ cacert ];

  nativeBuildInputs = [ pkg-config ];

  buildInputs = [
    dbus
    openssl
    aws-lc
  ];

  meta = {
    description = "Highly customizable Discord Rich Presence for MPRIS media players on Linux";
    homepage = "https://github.com/lazykern/mprisence";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ toasteruwu ];
    sourceProvenance = with lib.sourceTypes; [ fromSource ];
    mainProgram = "mprisence";
  };
})
