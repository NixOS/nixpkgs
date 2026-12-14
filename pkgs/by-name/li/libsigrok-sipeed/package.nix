{
  lib,
  stdenv,
  fetchFromGitHub,
  autoreconfHook,
  pkg-config,
  libzip,
  glib,
  libusb1,
  libftdi1,
  check,
  libserialport,
  doxygen,
  glibmm_2_4,
  python3,
  hidapi,
  libieee1284,
  bluez,
  sigrok-firmware-fx2lafw,
  unstableGitUpdater,
  writeShellScript,
}:
#To future maintainers this package should be deprecated and or removed when https://github.com/sigrokproject/libsigrok/pull/275 gets merged
stdenv.mkDerivation {
  pname = "libsigrok-sipeed";
  version = "0.6.0-unstable-2026-10-27";

  #Use sipeed fork since it seems to be more up to date and supports my device
  src = fetchFromGitHub {
    owner = "sipeed";
    repo = "libsigrok";
    rev = "bf6b346e597d112f48102fe6a7b2318c6d7b49e2";
    hash = "sha256-j0J0A9+aE1S2P02Ly50wIcvf6dZKkfhrMz7GX3gtkZ0=";
  };

  enableParallelBuilding = true;

  nativeBuildInputs = [
    autoreconfHook
    doxygen
    pkg-config
    python3
  ];
  buildInputs = [
    libzip
    glib
    libusb1
    libftdi1
    check
    libserialport
    glibmm_2_4
    hidapi
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [
    libieee1284
    bluez
  ];

  strictDeps = true;

  postInstall = ''
    mkdir -p $out/etc/udev/rules.d
    cp contrib/*.rules $out/etc/udev/rules.d

    mkdir -p "$out/share/sigrok-firmware/"
    cp ${sigrok-firmware-fx2lafw}/share/sigrok-firmware/* "$out/share/sigrok-firmware/"
  '';

  doInstallCheck = true;
  installCheckPhase = ''
    runHook preInstallCheck

    # assert that c++ bindings are included
    # note that this is only true for modern (>0.5) versions; the 0.3 series does not have these
    [[ -f $out/include/libsigrokcxx/libsigrokcxx.hpp ]] \
      || { echo 'C++ bindings were not generated; check configure output'; false; }

    runHook postInstallCheck
  '';

  passthru.updateScript = unstableGitUpdater {
    branch = "slogic-dev";
    tagConverter = writeShellScript "libsigrok-version" ''grep -Po '(?<=AC_INIT\(\[libsigrok\], \[).+(?=\])' configure.ac'';
  };

  meta = {
    description = "A fork of libsigrok with slogic devices support ";
    homepage = "https://github.com/sipeed/libsigrok/";
    license = lib.licenses.gpl3Plus;
    platforms = lib.platforms.linux ++ lib.platforms.darwin;
    maintainers = with lib.maintainers; [
      qubic
    ];
  };
}
