{
  lib,
  stdenv,
  fetchFromGitHub,
  chmlib,
  libzip,
  qt6,
  cmake,
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
=======
  gettext,
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  gettext,
=======
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  nix-update-script,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "uchmviewer";
  version = "8.6";

  src = fetchFromGitHub {
    owner = "eBookProjects";
    repo = "uChmViewer";
    tag = "v${finalAttrs.version}";
    hash = "sha256-y2ya2HjwC/TEdWrJ/o9lMgbWNenXQ2qK0TNkpSgDgls=";
  };

<<<<<<< HEAD
<<<<<<< HEAD
  nativeBuildInputs = [
    cmake
=======
<<<<<<< HEAD
<<<<<<< HEAD
  nativeBuildInputs = [
    cmake
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  strictDeps = true;
  __structuredAttrs = true;

  nativeBuildInputs = [
    cmake
    gettext
<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
  nativeBuildInputs = [
    cmake
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    qt6.wrapQtAppsHook
  ];

  buildInputs = [
    chmlib
    libzip
    qt6.qt5compat
    qt6.qtwebengine
  ];

  cmakeFlags = [
    (lib.cmakeBool "USE_WEBENGINE" true)
  ];

  postInstall = lib.optionalString stdenv.hostPlatform.isDarwin ''
    mkdir -p $out/{Applications,bin}
    mv $out/uchmviewer.app $out/Applications
    ln -s $out/Applications/uchmviewer.app/Contents/MacOS/uchmviewer $out/bin/uchmviewer
  '';

  passthru.updateScript = nix-update-script { };

  meta = {
    changelog = "https://github.com/eBookProjects/uChmViewer/releases/tag/v${finalAttrs.version}";
    description = "CHM (Winhelp) files viewer (fork of KchmViewer)";
    homepage = "https://github.com/eBookProjects/uChmViewer";
    license = lib.licenses.gpl3Plus;
    mainProgram = "uchmviewer";
    maintainers = with lib.maintainers; [ azuwis ];
    platforms = lib.platforms.unix;
  };
})
