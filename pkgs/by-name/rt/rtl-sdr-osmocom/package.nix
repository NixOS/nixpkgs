{
  lib,
  stdenv,
  fetchFromGitea,
  cmake,
  pkg-config,
  libusb1,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "rtl-sdr-osmocom";
  version = "2.0.1";

  strictDeps = true;
  __structuredAttrs = true;

  src = fetchFromGitea {
    domain = "gitea.osmocom.org";
    owner = "sdr";
    repo = "rtl-sdr";
    tag = "v${finalAttrs.version}";
    hash = "sha256-+RYSCn+wAkb9e7NRI5kLY8a6OXtJu7QcSUht1R6wDX0=";
  };

  outputs = [
    "out"
    "dev"
  ];

  nativeBuildInputs = [
    pkg-config
    cmake
  ];

  propagatedBuildInputs = [ libusb1 ];

  cmakeFlags = lib.optionals stdenv.hostPlatform.isLinux [
    "-DINSTALL_UDEV_RULES=ON"
    "-DWITH_RPC=ON"
  ];

  doInstallCheck = true;

  postPatch = ''
    substituteInPlace CMakeLists.txt \
      --replace '/etc/udev/rules.d' "$out/etc/udev/rules.d" \
      --replace "VERSION_INFO_PATCH_VERSION git" "VERSION_INFO_PATCH_VERSION ${lib.versions.patch finalAttrs.version}"

    substituteInPlace rtl-sdr.rules \
      --replace 'MODE:="0666"' 'ENV{ID_SOFTWARE_RADIO}="1", MODE="0660", GROUP="plugdev"'
  '';

  meta = {
    longDescription = "Rtl-sdr library by the Osmocom project";
    homepage = "https://gitea.osmocom.org/sdr/rtl-sdr";
    description = "Software to turn the RTL2832U into a SDR receiver";
    license = lib.licenses.gpl2Plus;
    maintainers = with lib.maintainers; [
      bjornfor
      skovati
      Tungsten842
    ];
    platforms = lib.platforms.unix;
    mainProgram = "rtl_sdr";
  };
})
