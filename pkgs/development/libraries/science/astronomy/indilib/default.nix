{
  stdenv,
  lib,
  fetchFromGitHub,
  bash,
  cmake,
  pkg-config,
  writableTmpDirAsHomeHook,
  cfitsio,
  curl,
  libusb1,
  kmod,
  zlib,
  boost,
  libev,
  liberfa,
  libnova,
  libtheora,
  libxisf,
  libjpeg,
  gsl,
  hidapi,
  httplib,
  fftw,
  nlohmann_json,
  rtl-sdr-librtlsdr,
  gtest,
  udevCheckHook,
  versionCheckHook,
  indi-full,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "indilib";
  version = "2.2.6.1";

  src = fetchFromGitHub {
    owner = "indilib";
    repo = "indi";
    rev = "v${finalAttrs.version}";
    hash = "sha256-BWD6797ci0HXoNdCFD1IEe+L4cDJt0tA9GBYKdFzNVA=";
  };

  nativeBuildInputs = [
    cmake
    pkg-config
  ];

  # tests need writable home
  nativeCheckInputs = [
    writableTmpDirAsHomeHook
  ];

  nativeInstallCheckInputs = [
    udevCheckHook
  ];

  buildInputs = [
    boost
    cfitsio
    curl
    fftw
    gsl
    hidapi
    httplib
    libev
    liberfa
    libjpeg
    libnova
    libtheora
    libusb1
    libxisf
    nlohmann_json
    rtl-sdr-librtlsdr
    zlib
  ];

  cmakeFlags = [
    "-DFIX_WARNINGS=OFF" # disable Werror, which can break the build on newer compilers
    "-DCMAKE_INSTALL_LIBDIR=lib"
    "-DINDI_SYSTEM_HIDAPILIB=ON"
    "-DINDI_SYSTEM_HTTPLIB=ON"
    "-DINDI_SYSTEM_JSONLIB=ON"
    "-DUDEVRULES_INSTALL_DIR=lib/udev/rules.d"
  ]
  ++ lib.optionals finalAttrs.finalPackage.doCheck [
    "-DINDI_SYSTEM_GTEST=ON"
    "-DINDI_BUILD_UNITTESTS=ON"
    "-DINDI_BUILD_INTEGTESTS=ON"
  ];

  checkInputs = [ gtest ];

  # tests seem to be broken on darwin
  doCheck = !stdenv.hostPlatform.isDarwin;
  doInstallCheck = true;

  # Socket address collisions between tests
  enableParallelChecking = false;

  # Floating point behavior on i686 causes test-scopesim failures. Preventing
  # extended precision fixes this problem.
  env = lib.optionalAttrs stdenv.hostPlatform.isi686 {
    NIX_CFLAGS_COMPILE = "-ffloat-store";
  };

  postFixup = lib.optionalString stdenv.hostPlatform.isLinux ''
    for f in $out/lib/udev/rules.d/*.rules
    do
      substituteInPlace $f --replace-quiet "/bin/sh" "${bash}/bin/sh" \
                           --replace-quiet "/sbin/modprobe" "${kmod}/sbin/modprobe"
    done
  '';

  passthru.tests = {
    # make sure 3rd party drivers compile with this indilib
    indi-full = indi-full.override {
      indilib = finalAttrs.finalPackage;
    };
  };

  meta = {
    homepage = "https://www.indilib.org/";
    description = "Implementation of the INDI protocol for POSIX operating systems";
    changelog = "https://github.com/indilib/indi/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.lgpl2Plus;
    mainProgram = "indiserver";
    maintainers = with lib.maintainers; [
      sheepforce
      returntoreality
    ];
    platforms = lib.platforms.unix;
  };
})
