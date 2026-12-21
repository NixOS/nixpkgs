{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  pkg-config,
  glib,
  linuxHeaders,
  mink-idl-compiler,
  openssl,
  python3,
  qcbor,
  qcomtee,
  nix-update-script,
  taDir ? "/run/current-system/sw/lib/qtee-tas",
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "minkipc";
  version = "1.3.0";

  src = fetchFromGitHub {
    owner = "qualcomm";
    repo = "minkipc";
    tag = "v${finalAttrs.version}";
    fetchSubmodules = true;
    hash = "sha256-K7Zo0go+s9T/eGUEuEjXkJH22xXc5C5XtIerKoAeIpU=";
  };

  nativeBuildInputs = [
    cmake
    mink-idl-compiler
    pkg-config
    python3
  ];

  buildInputs = [
    glib
    linuxHeaders
    openssl
    qcbor
    qcomtee
  ];

  postPatch = ''
    patchShebangs qtee_supplicant/sfs_config.in
  '';

  cmakeFlags = [
    (lib.cmakeFeature "CMAKE_INSTALL_INCLUDEDIR" "include")
    (lib.cmakeFeature "CMAKE_INSTALL_LIBDIR" "lib")
    (lib.cmakeBool "BUILD_UNITTEST" true)
    (lib.cmakeBool "USE_GLIB" true)
    (lib.cmakeFeature "MINKIDLC_BIN_DIR" "${mink-idl-compiler}/bin")
    (lib.cmakeFeature "QCBOR_DIR_HINT" "${qcbor}")
    (lib.cmakeFeature "QCOMTEE_DIR_HINT" "${qcomtee}")
    (lib.cmakeFeature "SYSTEMD_UNIT_DIR" "${placeholder "out"}/lib/systemd/system")
    (lib.cmakeFeature "UDEV_DIR" "${placeholder "out"}/lib/udev/rules.d")
    (lib.cmakeFeature "TA_DIR" taDir)
    (lib.cmakeFeature "DISTRO_GROUP" "qcomtee")
  ];

  strictDeps = true;
  __structuredAttrs = true;
  enableParallelBuilding = true;

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Qualcomm Mink IPC libraries, QTEE supplicant, and listeners";
    homepage = "https://github.com/qualcomm/minkipc";
    changelog = "https://github.com/qualcomm/minkipc/releases/tag/${finalAttrs.src.tag}";
    license = with lib.licenses; [
      bsd2
      bsd3
    ];
    maintainers = with lib.maintainers; [ dmfrpro ];
    platforms = [
      "aarch64-linux"
      "armv7l-linux"
    ];
    mainProgram = "qtee_supplicant";
  };
})
