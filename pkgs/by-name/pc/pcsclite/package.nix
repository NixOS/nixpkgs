{
  stdenv,
  lib,
  fetchFromGitLab,
  meson,
  ninja,
  flex,
  pkg-config,
  perl,
  python3,
  dbus,
  polkit,
  systemdLibs,
  udev,
  dbusSupport ? stdenv.hostPlatform.isLinux,
  systemdSupport ? lib.meta.availableOn stdenv.hostPlatform systemdLibs,
  udevSupport ? dbusSupport,
  libusb1,
  testers,
  nix-update-script,
  pname ? "pcsclite",
  polkitSupport ? false,
  nixosTests,
  runCommand,
  bashNonInteractive,
}:

stdenv.mkDerivation (finalAttrs: {
  inherit pname;
  version = "2.5.4";

  outputs = [
    "out"
    "lib"
    "dev"
    "doc"
    "man"
  ];

  src = fetchFromGitLab {
    domain = "salsa.debian.org";
    owner = "rousseau";
    repo = "PCSC";
    tag = finalAttrs.version;
    hash = "sha256-nplGXpm8VFcoY58Ciqd1QFiM0R1JKp4dW/7QbZYBcVY=";
  };

  mesonFlags = [
    (lib.mesonOption "sysconfdir" "/etc")
    # The OS should care on preparing the drivers into this location
    (lib.mesonOption "usbdropdir" "/var/lib/pcsc/drivers")
    (lib.mesonBool "libsystemd" systemdSupport)
    (lib.mesonBool "polkit" polkitSupport)
    (lib.mesonOption "ipcdir" "/run/pcscd")
  ]
  ++ lib.optionals systemdSupport [
    (lib.mesonOption "systemdunit" "system")
  ]
  ++ lib.optionals (!udevSupport) [
    (lib.mesonBool "libudev" false)
  ];

  postPatch = ''
    substituteInPlace src/libredirect.c src/spy/libpcscspy.c \
      --replace-fail "libpcsclite_real.so.1" "$lib/lib/libpcsclite_real.so.1"
    substituteInPlace meson.build \
      --replace-fail \
        "install_dir : get_option('sysconfdir') / 'default'" \
        "install_dir : '${placeholder "out"}/etc/default'"
  ''
  + lib.optionalString systemdSupport ''
    substituteInPlace meson.build \
      --replace-fail \
        "systemdsystemunitdir = systemd.get_variable(pkgconfig : 'systemd' + systemdunit + 'unitdir')" \
        "systemdsystemunitdir = '${placeholder "out"}/lib/systemd/system'"
    substituteInPlace meson.build \
      --replace-fail \
        "sysusersdir = systemd.get_variable(pkgconfig : 'sysusersdir')" \
        "sysusersdir = '${placeholder "out"}/lib/sysusers.d'"
  ''
  + lib.optionalString polkitSupport ''
    substituteInPlace meson.build \
      --replace-fail \
        "install_dir : polkit_dep.get_variable('policydir')" \
        "install_dir : '${placeholder "out"}/share/polkit-1/actions'"
  '';

  postInstall = ''
    # pcsc-spy is a debugging utility and it drags python into the closure
    moveToOutput bin/pcsc-spy "$dev"
    patchShebangs --host "$dev/bin/pcsc-spy"
  '';

  __structuredAttrs = true;
  separateDebugInfo = true;
  strictDeps = true;

  nativeBuildInputs = [
    meson
    ninja
    flex
    pkg-config
    perl
  ];

  buildInputs = [
    bashNonInteractive # Shebang of the installed share/doc/pcsc-lite/setup_spy.sh
    python3
  ]
  ++ lib.optionals systemdSupport [ systemdLibs ]
  ++ lib.optionals (!systemdSupport && udevSupport) [ udev ]
  ++ lib.optionals dbusSupport [ dbus ]
  ++ lib.optionals polkitSupport [ polkit ]
  ++ lib.optionals (!udevSupport) [ libusb1 ];

  passthru = {
    tests = {
      nixos = nixosTests.pcsclite;
      pkg-config = testers.testMetaPkgConfig finalAttrs.finalPackage;
      version = testers.testVersion {
        package = finalAttrs.finalPackage;
        command = "pcscd --version";
      };
      pcsc-spy = runCommand "pcsc-spy-test" { } ''
        status=0
        ${finalAttrs.finalPackage.dev}/bin/pcsc-spy --help > help.txt 2>&1 || status=$?
        test "$status" -eq 1
        grep -F "Usage: pcsc-spy" help.txt
        touch "$out"
      '';
    };
    updateScript = nix-update-script { };
  };

  meta = {
    description = "Middleware to access a smart card using SCard API (PC/SC)";
    homepage = "https://pcsclite.apdu.fr/";
    changelog = "https://salsa.debian.org/rousseau/PCSC/-/blob/${finalAttrs.version}/ChangeLog";
    license = lib.licenses.bsd3;
    mainProgram = "pcscd";
    maintainers = [ lib.maintainers.anthonyroussel ];
    pkgConfigModules = [ "libpcsclite" ];
    platforms = lib.platforms.unix;
    broken = !(polkitSupport -> dbusSupport) || !(systemdSupport -> dbusSupport);
  };
})
