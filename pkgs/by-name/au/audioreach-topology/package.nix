{
  lib,
  stdenvNoCC,
  fetchFromGitHub,
  alsa-utils,
  cmake,
  gitUpdater,
  gnum4,
  python3,
}:

stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "audioreach-topology";
  version = "1.0.6";

  src = fetchFromGitHub {
    owner = "linux-msm";
    repo = "audioreach-topology";
    tag = "v${finalAttrs.version}";
    hash = "sha256-hnbc89qgxq8Gcgvu8PMz6f1PiClc94rC96LGqKyxdPk=";
  };

  __structuredAttrs = true;
  strictDeps = true;

  nativeBuildInputs = [
    alsa-utils
    cmake
    gnum4
    python3
  ];

  env.FW_LOCATION = "${placeholder "out"}/lib/firmware";

  passthru.updateScript = gitUpdater {
    rev-prefix = "v";
  };

  meta = {
    description = "AudioReach topology files for Qualcomm platforms";
    homepage = "https://github.com/linux-msm/audioreach-topology";
    changelog = "https://github.com/linux-msm/audioreach-topology/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.bsd3;
    maintainers = with lib.maintainers; [ dmfrpro ];
    platforms = lib.platforms.linux;
  };
})
