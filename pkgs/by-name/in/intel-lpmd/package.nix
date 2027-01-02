{
  lib,
  stdenv,
  fetchFromGitHub,
  autoreconfHook,
  pkg-config,
  glib,
  gtk-doc,
  libnl,
  libxml2,
  systemdLibs,
  upower,
  coreutils,
  versionCheckHook,
  nix-update-script,
  configDirPrefix ? "/etc",
}:
let
  defaultConfigDir = "/share/intel-lpmd";
in
stdenv.mkDerivation (finalAttrs: {
  pname = "intel-lpmd";
  version = "0.1.1";

  src = fetchFromGitHub {
    owner = "intel";
    repo = "intel-lpmd";
    tag = "v${finalAttrs.version}";
    hash = "sha256-3E5HJdUlpTYlB7wlfYVUaeI6xdClYuB+v4BeaATnwDQ=";
  };

  strictDeps = true;
  __structuredAttrs = true;

  nativeBuildInputs = [
    glib
    autoreconfHook
    pkg-config
    gtk-doc
  ];

  buildInputs = [
    glib
    libnl
    libxml2
    systemdLibs
    upower
  ];

  postPatch = ''
    substituteInPlace "data/Makefile.am" \
      --replace-fail 'lpmd_configdir = $(lpmd_confdir)' 'lpmd_configdir = ${placeholder "out"}${defaultConfigDir}'

    substituteInPlace "data/org.freedesktop.intel_lpmd.service.in" \
      --replace-fail "/bin/false" "${lib.getExe' coreutils "false"}"
  '';

  configureFlags = [
    "--sysconfdir=${configDirPrefix}"
    "--localstatedir=/var"
    "--with-dbus-sys-dir=${placeholder "out"}/share/dbus-1/system.d"
    "--with-systemdsystemunitdir=${placeholder "out"}/lib/systemd/system"
  ];

  doInstallCheck = true;
  nativeInstallCheckInputs = [ versionCheckHook ];

  passthru.updateScript = nix-update-script { };

  meta = {
    homepage = "https://github.com/intel/intel-lpmd";
    description = "Daemon that optimizes active idle power on Intel CPUs";
    longDescription = ''
      Intel Low Power Mode Daemon selects the most power-efficient CPUs based
      on a configuration file or CPU topology. Depending on system utilization
      and other hints, it puts the system into Low Power Mode by activating the
      power-efficient CPUs and disabling the rest, and restores the system from
      Low Power Mode by activating all CPUs.
    '';
    platforms = [ "x86_64-linux" ];
    license = lib.licenses.gpl2Plus;
    maintainers = [ lib.maintainers.merrkry ];
    mainProgram = "intel_lpmd";
  };
})
