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
<<<<<<< HEAD
<<<<<<< HEAD
  version = "1.9.2";
=======
<<<<<<< HEAD
  version = "1.9.2";
=======
  version = "1.10.0";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "1.10.0";
=======
  version = "1.9.2";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  src = fetchFromGitHub {
    owner = "lazykern";
    repo = "mprisence";
    tag = "v${finalAttrs.version}";
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
<<<<<<< HEAD
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    hash = "sha256-NcHUEwAPfB1olyJ0D3fjpJcmgmMyew0hKAYPJpNFV+4=";
  };

  cargoHash = "sha256-9lVHV2R+Di4R2FAEhZ9IG0gsgBThLf9+oJEJLUJ/9ZM=";
<<<<<<< HEAD
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
    hash = "sha256-ra7n2Fx5YnfmSL6o9zFpnw4vI+muygpYbj2L82pMP+A=";
  };

  cargoHash = "sha256-BpNPGlO/Ii6rsjOhBUIyMKRh0ElM0hwbhQVBlK8QCWA=";
<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
    hash = "sha256-NcHUEwAPfB1olyJ0D3fjpJcmgmMyew0hKAYPJpNFV+4=";
  };

  cargoHash = "sha256-9lVHV2R+Di4R2FAEhZ9IG0gsgBThLf9+oJEJLUJ/9ZM=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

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
