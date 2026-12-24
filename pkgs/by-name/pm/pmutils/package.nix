{
  lib,
  stdenv,
  fetchurl,
  coreutils,
  gnugrep,
  util-linux,
  kmod,
  procps,
  kbd,
  dbus,
  bashNonInteractive,
  testers,
}:

let

  binPath = lib.makeBinPath [
    coreutils
    gnugrep
    util-linux
    kmod
    procps
    kbd
    dbus
  ];

  sbinPath = lib.makeSearchPathOutput "bin" "sbin" [ procps ];

in

stdenv.mkDerivation (finalAttrs: {
  pname = "pm-utils";
  version = "1.4.1";

  src = fetchurl {
    url = "https://pm-utils.freedesktop.org/releases/pm-utils-${finalAttrs.version}.tar.gz";
    hash = "sha256-jtiZAyhm2IspM6HTTMdeiuQtzeIOHMIYNrqq49Q3DAs=";
  };

  buildInputs = [
    bashNonInteractive
  ];

  strictDeps = true;

  configureFlags = [ "--sysconfdir=/etc" ];

  preConfigure = ''
    # Install the manpages (xmlto isn't really needed).
    substituteInPlace man/Makefile.in --replace-fail '@HAVE_XMLTO_TRUE@' ""

    # Set the PATH properly.
    substituteInPlace pm/pm-functions.in --replace-fail '/sbin:/usr/sbin:/bin:/usr/bin' '$PATH:${binPath}:${sbinPath}'

    substituteInPlace src/pm-action.in --replace-fail 'tr ' '${lib.getExe' coreutils "tr"} '

    substituteInPlace pm/sleep.d/00logging --replace-fail /bin/uname "${lib.getExe' coreutils "uname"}"

    substituteInPlace pm/sleep.d/90clock --replace-fail /sbin/hwclock hwclock
  '';

  postInstall = ''
    # Remove some hooks that have doubtful usefulness.  See
    # http://zinc.canonical.com/~cking/power-benchmarking/pm-utils-results/results.txt.
    # In particular, journal-commit breaks things if you have
    # read-only bind mounts, since it ends up remounting the
    # underlying filesystem read-only.
    rm $out/lib/pm-utils/power.d/{journal-commit,readahead}
  '';

  passthru.tests.pkg-config = testers.testMetaPkgConfig finalAttrs.finalPackage;

  __structuredAttrs = true;

  meta = {
    homepage = "https://pm-utils.freedesktop.org/wiki/";
    description = "Small collection of scripts that handle suspend and resume on behalf of HAL";
    license = lib.licenses.gpl2Plus;
    platforms = lib.platforms.linux;
    pkgConfigModules = [ "pm-utils" ];
  };
})
