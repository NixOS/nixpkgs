{
  lib,
  stdenv,
  argp-standalone,
  dbus,
  dbus_cplusplus,
  fetchurl,
  libavc1394,
  libconfig,
  libiec61883,
  libraw1394,
  expat,
  pkg-config,
  python3,
  scons,
  which,
  withMixer ? false,
  qt5,
  udevCheckHook,
  testers,
}:

let
  python = python3.withPackages (
    pkgs:
    with pkgs;
    (
      [
        distutils
      ]
      ++ lib.optionals withMixer [
        pyqt5
        dbus-python
      ]
    )
  );
in
stdenv.mkDerivation (finalAttrs: {
  pname = "ffado";
  version = "2.5.0";

  outputs = [
    "out"
    "bin"
    "dev"
  ];

  src = fetchurl {
    url = "https://www.ffado.org/files/libffado-${finalAttrs.version}.tgz";
    hash = "sha256-JcEtk9U5iPPK+ZZSNu03nxZ6vePqTMYzsTTuYlTYfKE=";
  };

  prePatch = ''
    substituteInPlace ./support/tools/ffado-diag.in \
      --replace-fail /lib/modules/ "/run/booted-system/kernel-modules/lib/modules/"

    # prevent build tools from leaking into closure
    substituteInPlace support/tools/SConscript --replace-fail \
      'support/tools/ffado-diag --static' \
      "echo '"'See `nix-store --query --tree ${placeholder "out"}`.'"'"
  ''
  + lib.optionalString (!stdenv.buildPlatform.canExecute stdenv.hostPlatform) ''
    # skip the CC sanity check, since that requires invoking cross-compiled binaries during build
    substituteInPlace SConstruct \
      --replace-fail 'conf.CompilerCheck()' 'True' \
      --replace-fail "pkg-config" "$PKG_CONFIG"
    substituteInPlace admin/pkgconfig.py \
      --replace-fail "pkg-config" "$PKG_CONFIG"
  '';

  nativeBuildInputs = [
    scons
    pkg-config
    which
    udevCheckHook
  ]
  ++ lib.optionals withMixer [
    python
    python.pkgs.pyqt5
    qt5.wrapQtAppsHook
  ];

  prefixKey = "PREFIX=";
  sconsFlags = [
    "CUSTOM_ENV=True" # tell SConstruct to use nixpkgs' CC/CXX/CFLAGS
    "DETECT_USERSPACE_ENV=False"
    "DEBUG=False"
    "ENABLE_ALL=True"
    "BUILD_TESTS=True"
    "BUILD_MIXER=${if withMixer then "True" else "False"}"
    "UDEVDIR=${placeholder "out"}/lib/udev/rules.d"
    "PYPKGDIR=${placeholder "out"}/${python.sitePackages}"
    "BINDIR=${placeholder "bin"}/bin"
    "INCLUDEDIR=${placeholder "dev"}/include"
    "PYTHON_INTERPRETER=${python.interpreter}"
    "SERIALIZE_USE_EXPAT=True"
  ];

  buildInputs = [
    dbus
    dbus_cplusplus
    libavc1394
    libconfig
    libiec61883
    libraw1394
    expat
    python
  ]
  ++ lib.optionals (!stdenv.hostPlatform.isGnu) [
    argp-standalone
  ];

  env = lib.optionalAttrs (!stdenv.hostPlatform.isGnu) {
    NIX_LDFLAGS = "-largp";
  };

  enableParallelBuilding = true;
  dontWrapQtApps = true;
  strictDeps = true;
  doInstallCheck = true;
  __structuredAttrs = true;

  preFixup = lib.optionalString withMixer ''
    wrapQtApp "$bin/bin/ffado-mixer"
  '';

  passthru.tests.pkg-config = testers.testMetaPkgConfig finalAttrs.finalPackage;

  meta = {
    homepage = "http://www.ffado.org";
    description = "FireWire audio drivers";
    license = lib.licenses.gpl3;
    maintainers = with lib.maintainers; [
      michojel
    ];
    platforms = lib.platforms.linux;
    pkgConfigModules = [ "libffado" ];
  };
})
