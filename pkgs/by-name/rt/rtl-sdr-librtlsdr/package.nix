{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  pkg-config,
  libusb1,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "rtl-sdr-librtlsdr";
  version = "0.9.0";

  strictDeps = true;
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "librtlsdr";
    repo = "librtlsdr";
    tag = "v${finalAttrs.version}";
    hash = "sha256-I1rbywQ0ZBw26wZdtMBkfpj7+kv09XKrrcoDuhIkRmw=";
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
    longDescription = ''
      Fork of the rtl-sdr library by the Osmocom project. A list of differences
      can be found here: https://github.com/librtlsdr/librtlsdr/blob/master/README_improvements.md
    '';
    homepage = "https://github.com/librtlsdr/librtlsdr";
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
