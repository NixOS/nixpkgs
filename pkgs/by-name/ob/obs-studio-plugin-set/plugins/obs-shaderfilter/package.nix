{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  obs-studio,
  qt6,
  nix-update-script,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "obs-shaderfilter";
  version = "2.6.1";

  strictDeps = true;
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "exeldro";
    repo = "obs-shaderfilter";
    tag = finalAttrs.version;
    hash = "sha256-wlilfhytjG5qQvdbOEE75T/jWr160KBwTGI8cZ06ihQ=";
  };

  nativeBuildInputs = [ cmake ];
  buildInputs = [
    obs-studio
    qt6.qtbase
  ];

  env.NIX_CFLAGS_COMPILE = toString [
    (if stdenv.cc.isClang then "-Wno-error=unused-function" else "-Wno-error=discarded-qualifiers")
    "-Wno-error=deprecated-declarations"
  ];

  cmakeFlags = [
    (lib.cmakeBool "BUILD_OUT_OF_TREE" true)
    (lib.cmakeBool "LINUX_PORTABLE" false)
  ];

  dontWrapQtApps = true;

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "OBS Studio filter for applying an arbitrary shader to a source";
    homepage = "https://github.com/exeldro/obs-shaderfilter";
    maintainers = with lib.maintainers; [
      flexiondotorg
      mistyttm
    ];
    license = lib.licenses.gpl2Plus;
    inherit (obs-studio.meta) platforms;
  };
})
