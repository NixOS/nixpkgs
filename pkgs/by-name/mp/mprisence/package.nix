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
  version = "1.10.0";

  src = fetchFromGitHub {
    owner = "lazykern";
    repo = "mprisence";
    tag = "v${finalAttrs.version}";
    hash = "sha256-ra7n2Fx5YnfmSL6o9zFpnw4vI+muygpYbj2L82pMP+A=";
  };

  cargoHash = "sha256-BpNPGlO/Ii6rsjOhBUIyMKRh0ElM0hwbhQVBlK8QCWA=";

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
