{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  obs-studio,
  pkg-config,
  libvncserver,
  nix-update-script,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "obs-vnc";
  version = "0.6.2";

  strictDeps = true;
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "norihiro";
    repo = "obs-vnc";
    tag = finalAttrs.version;
    hash = "sha256-bveTfyhHH7RAM24Lp0mWlt52ao9Rn6vCuKjfQH+B8Rw=";
  };

  nativeBuildInputs = [
    cmake
    pkg-config
  ];
  buildInputs = [
    libvncserver
    obs-studio
  ];

  cmakeFlags = [
    (lib.cmakeBool "LINUX_PORTABLE" false)
  ];

  passthru.updateScript = nix-update-script { extraArgs = [ "--use-github-releases" ]; };

  meta = {
    description = "VNC viewer integrated into OBS Studio as a source plugin";
    homepage = "https://github.com/norihiro/obs-vnc";
    maintainers = with lib.maintainers; [
      flexiondotorg
      mistyttm
    ];
    license = lib.licenses.gpl2Only;
    inherit (obs-studio.meta) platforms;
  };
})
