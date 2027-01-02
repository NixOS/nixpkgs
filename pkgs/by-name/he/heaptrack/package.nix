{
  lib,
  stdenv,
  fetchFromGitLab,
  cmake,
  makeBinaryWrapper,
  zlib,
  boost,
  libunwind,
  elfutils,
  sparsehash,
  zstd,
  kdePackages,
  rustc-demangle,
}:

stdenv.mkDerivation {
  pname = "heaptrack";
  version = "1.5.0-unstable-2026-12-19";

  src = fetchFromGitLab {
    domain = "invent.kde.org";
    owner = "sdk";
    repo = "heaptrack";
    rev = "a872f4c42f5491bdb80f1dce6b32d82f61825e6f";
    hash = "sha256-+IrADFC9915d4T5jfChENDnII+5ziiFVVjPvrxM7u38=";
  };

  nativeBuildInputs = [
    cmake
    kdePackages.extra-cmake-modules
    makeBinaryWrapper
    kdePackages.wrapQtAppsHook
  ];

  buildInputs = [
    zlib
    boost
    libunwind
    sparsehash
    zstd
    rustc-demangle
  ]
  ++ (with kdePackages; [
    qtbase
    kio
    kitemmodels
    threadweaver
    kconfigwidgets
    kcoreaddons
    kdiagram
  ])

  ++ lib.optionals stdenv.hostPlatform.isLinux [
    elfutils
  ];

  postPatch = ''
    substituteInPlace src/interpret/demangler.cpp \
      --replace-fail "librustc_demangle.so" "${rustc-demangle}/lib/librustc_demangle.so"
  '';

  postInstall = lib.optionalString stdenv.hostPlatform.isDarwin ''
    makeWrapper \
      $out/Applications/KDE/heaptrack_gui.app/Contents/MacOS/heaptrack_gui \
      $out/bin/heaptrack_gui
  '';

  meta = {
    description = "Heap memory profiler for Linux";
    homepage = "https://github.com/KDE/heaptrack";
    license = lib.licenses.lgpl21Plus;
    mainProgram = "heaptrack_gui";
    maintainers = with lib.maintainers; [ evanwporter ];
    platforms = lib.platforms.unix;
  };
}
