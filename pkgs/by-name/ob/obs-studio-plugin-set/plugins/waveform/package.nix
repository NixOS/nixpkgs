{
  stdenv,
  lib,
  fetchFromGitHub,
  cmake,
  obs-studio,
  pkg-config,
  fftwFloat,
  nix-update-script,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "waveform";
  version = "1.9.1";

  strictDeps = true;
  __structuredAttrs = true;

  src = fetchFromGitHub {
    fetchSubmodules = true;
    owner = "phandasm";
    repo = "waveform";
    tag = "v${finalAttrs.version}";
    hash = "sha256-kSOny91aqR5smge3DjuzbR5zaHNwaaJNWg8DJkYv6K0=";
  };

  nativeBuildInputs = [
    cmake
    pkg-config
  ];

  buildInputs = [
    obs-studio
    fftwFloat
  ];

  cmakeFlags = [
    (lib.cmakeBool "PACKAGED_INSTALL" true)
    (lib.cmakeBool "ENABLE_X86_SIMD" stdenv.hostPlatform.isx86_64)
  ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Audio spectral analysis plugin for OBS";
    homepage = "https://github.com/phandasm/waveform";
    maintainers = with lib.maintainers; [
      matthewcroughan
      mistyttm
    ];
    license = lib.licenses.gpl3;
    platforms = lib.platforms.linux;
  };
})
