{
  stdenv,
  lib,
  fetchFromGitHub,
  cmake,
  obs-studio,
  nix-update-script,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "obs-replay-source";
  version = "1.8.2";

  strictDeps = true;
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "exeldro";
    repo = "obs-replay-source";
    tag = finalAttrs.version;
    hash = "sha256-sL9bbIoqLbRHunBw4OLdTkgF4S/H1B3afXJP/9dw7F0=";
  };

  nativeBuildInputs = [ cmake ];
  buildInputs = [ obs-studio ];

  env.NIX_CFLAGS_COMPILE = "-Wno-error=deprecated-declarations";

  cmakeFlags = [
    (lib.cmakeBool "LINUX_PORTABLE" false)
  ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Replay source for OBS studio";
    homepage = "https://github.com/exeldro/obs-replay-source";
    license = lib.licenses.gpl2Only;
    maintainers = with lib.maintainers; [
      flexiondotorg
      pschmitt
      mistyttm
    ];
    inherit (obs-studio.meta) platforms;
  };
})
