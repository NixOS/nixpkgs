{
  lib,
  stdenv,
  fetchFromGitHub,
  obs-studio,
  cmake,
  qt6,
  ndi,
  curl,
  nix-update-script,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "distroav";
  version = "6.2.2";

  strictDeps = true;
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "DistroAV";
    repo = "DistroAV";
    tag = finalAttrs.version;
    hash = "sha256-5lPIF4KBXx9zdDm5Z+JLcvBtqHzzXUwWjRCTwdmRjtg=";
  };

  nativeBuildInputs = [
    cmake
    qt6.qtbase
  ];

  buildInputs = [
    obs-studio
    qt6.qtbase
    ndi
    curl
  ];

  # Modify plugin-main.cpp file to fix ndi libs path
  patches = [ ./hardcode-ndi-path.patch ];

  postPatch = ''
    # Add path (variable added in hardcode-ndi-path.patch
    substituteInPlace src/plugin-main.cpp --replace-fail "@NDI@" "${ndi}"

    # Replace bundled NDI SDK with the upstream version
    # (This fixes soname issues)
    rm -rf lib/ndi
    ln -s ${ndi}/include lib/ndi
  '';

  cmakeFlags = [ (lib.cmakeBool "ENABLE_QT" true) ];

  env.NIX_CFLAGS_COMPILE = "-Wno-deprecated-declarations";

  dontWrapQtApps = true;

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Network A/V plugin for OBS Studio (formerly obs-ndi)";
    homepage = "https://github.com/DistroAV/DistroAV";
    license = lib.licenses.gpl2;
    maintainers = with lib.maintainers; [
      globule655
      mistyttm
    ];
    inherit (obs-studio.meta) platforms;
  };
})
