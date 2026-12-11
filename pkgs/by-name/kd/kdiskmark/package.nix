{
  stdenv,
  lib,
  fio,
  cmake,
  fetchFromGitHub,
  kdePackages,
}:
stdenv.mkDerivation (finalAttrs: {
  pname = "kdiskmark";
  version = "3.3.0";

  src = fetchFromGitHub {
    owner = "jonmagon";
    repo = "kdiskmark";
    rev = finalAttrs.version;
    hash = "sha256-cdKkOe5BbzF8K+buwctsSMlw4ko0DrNHZ2HwJA9Det4=";
    fetchSubmodules = true;
  };

<<<<<<< HEAD
<<<<<<< HEAD
  nativeBuildInputs = with kdePackages; [
    cmake
    extra-cmake-modules
=======
<<<<<<< HEAD
<<<<<<< HEAD
  nativeBuildInputs = with kdePackages; [
    cmake
    extra-cmake-modules
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  strictDeps = true;
  __structuredAttrs = true;

  nativeBuildInputs = with kdePackages; [
    cmake
<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
  nativeBuildInputs = with kdePackages; [
    cmake
    extra-cmake-modules
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    wrapQtAppsHook
  ];

  buildInputs = with kdePackages; [
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
=======
    # find_package(ECM) only searches host inputs under strictDeps
    extra-cmake-modules
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    # find_package(ECM) only searches host inputs under strictDeps
    extra-cmake-modules
=======
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    qtbase
    qttools
    polkit-qt-1
  ];

  preConfigure = ''
    substituteInPlace CMakeLists.txt \
      --replace-fail \$\{POLKITQT-1_POLICY_FILES_INSTALL_DIR\} $out/share/polkit-1/actions
  '';

  qtWrapperArgs = [
    "--prefix"
    "PATH"
    ":"
    (lib.makeBinPath [ fio ])
  ];

  meta = {
    description = "HDD and SSD benchmark tool with a friendly graphical user interface";
    longDescription = ''
      If kdiskmark is not run as root it can rely on polkit to get the necessary
      privileges. In this case you must install it with `environment.systemPackages`
      on NixOS, nix-env will not work.
    '';
    homepage = "https://github.com/JonMagon/KDiskMark";
    maintainers = [ lib.maintainers.symphorien ];
    license = lib.licenses.gpl3Only;
    platforms = lib.platforms.linux;
    mainProgram = "kdiskmark";
  };
})
