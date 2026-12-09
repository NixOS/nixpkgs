{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  cairo,
  obs-studio,
  pango,
  pkg-config,
  nix-update-script,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "obs-text-pthread";
  version = "3.0.0";

  strictDeps = true;
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "norihiro";
    repo = "obs-text-pthread";
    tag = finalAttrs.version;
    hash = "sha256-ijyjfnYui31W7jabozNt09LE4aG+kw6JvcnzvICt6Is=";
  };

  nativeBuildInputs = [
    cmake
    pkg-config
  ];
  buildInputs = [
    cairo
    obs-studio
    pango
  ];

  cmakeFlags = [
    (lib.cmakeBool "LINUX_PORTABLE" false)
  ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Rich text source plugin for OBS Studio";
    homepage = "https://github.com/norihiro/obs-text-pthread";
    maintainers = with lib.maintainers; [
      flexiondotorg
      mistyttm
    ];
    license = lib.licenses.gpl2Plus;
    inherit (obs-studio.meta) platforms;
  };
})
