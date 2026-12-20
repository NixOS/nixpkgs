{
  lib,
  stdenv,
  fetchFromGitHub,
  coreutils,
  gettext,
  bashNonInteractive,
  bzip2,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "sysstat";
  version = "12.8.1";

  strictDeps = true;
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "sysstat";
    repo = "sysstat";
    tag = "v${finalAttrs.version}";
    hash = "sha256-5OTsYpN3uKqdr45cDkabPzt/3RnGCMElKodff3sgFEQ=";
  };

  nativeBuildInputs = [
    gettext
  ];

  buildInputs = [
    bashNonInteractive
  ];

  env = {
    PATH_CP = "${coreutils}/bin/cp";
    PATH_CHKCONFIG = "/no-such-program";
    BZIP = "${bzip2.bin}/bin/bzip2";
    SYSTEMCTL = "systemctl";
    COMPRESS_MANPG = "n";
  };

  makeFlags = [
    "SYSCONFIG_DIR=$(out)/etc"
    "IGNORE_FILE_ATTRIBUTES=y"
    "CHOWN=true"
  ];
  installTargets = [
    "install_base"
    "install_nls"
    "install_man"
  ];

  outputs = [
    "out"
    "man"
    "doc"
  ];

  patches = [ ./install.patch ];

  meta = {
    mainProgram = "iostat";
    homepage = "https://sysstat.github.io/";
    description = "Collection of performance monitoring tools for Linux (such as sar, iostat and pidstat)";
    license = lib.licenses.gpl2Plus;
    platforms = lib.platforms.linux;
    maintainers = [ lib.maintainers.hensoko ];
  };
})
