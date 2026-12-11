{
  stdenv,
  lib,
  fetchFromGitHub,
  cmake,
  hidapi,
  udevCheckHook,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "headsetcontrol";
<<<<<<< HEAD
<<<<<<< HEAD
  version = "4.3.0";
=======
<<<<<<< HEAD
  version = "4.3.0";
=======
  version = "4.4.0";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "4.4.0";
=======
  version = "4.3.0";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  src = fetchFromGitHub {
    owner = "Sapd";
    repo = "HeadsetControl";
    rev = finalAttrs.version;
<<<<<<< HEAD
<<<<<<< HEAD
    sha256 = "sha256-+zr7ifvONp3l/gEa/UeB2ovziLcoE89Tqu9TZ+ChcDs=";
=======
<<<<<<< HEAD
    sha256 = "sha256-+zr7ifvONp3l/gEa/UeB2ovziLcoE89Tqu9TZ+ChcDs=";
=======
    sha256 = "sha256-meKXnQwr50N2VBBfl8DBM5+LMOQAw08xs34f1PkUsWo=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    sha256 = "sha256-meKXnQwr50N2VBBfl8DBM5+LMOQAw08xs34f1PkUsWo=";
=======
    sha256 = "sha256-+zr7ifvONp3l/gEa/UeB2ovziLcoE89Tqu9TZ+ChcDs=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  nativeBuildInputs = [
    cmake
    udevCheckHook
  ];

  buildInputs = [
    hidapi
  ];

  doInstallCheck = true;

  meta = {
    description = "Sidetone and Battery status for Logitech G930, G533, G633, G933 SteelSeries Arctis 7/PRO 2019 and Corsair VOID (Pro)";
    longDescription = ''
      A tool to control certain aspects of USB-connected headsets on Linux. Currently,
      support is provided for adjusting sidetone, getting battery state, controlling
      LEDs, and setting the inactive time.
    '';
    homepage = "https://github.com/Sapd/HeadsetControl";
    license = lib.licenses.gpl3Plus;
    mainProgram = "headsetcontrol";
    maintainers = with lib.maintainers; [ leixb ];
    platforms = lib.platforms.all;
  };
})
