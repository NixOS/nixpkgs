{
  lib,
  stdenv,
  fetchFromGitHub,
  autoconf,
  automake,
  bashNonInteractive,
  which,
  procps,
  kbd,
  nixosTests,
}:

stdenv.mkDerivation {
  pname = "logkeys";
  version = "2018-01-22";

  src = fetchFromGitHub {
    owner = "kernc";
    repo = "logkeys";
    rev = "7a9f19fb6b152d9f00a0b3fe29ab266ff1f88129";
    sha256 = "1k6kj0913imwh53lh6hrhqmrpygqg2h462raafjsn7gbd3vkgx8n";
  };

  strictDeps = true;
  __structuredAttrs = true;

  nativeBuildInputs = [
    autoconf
    automake
    which
  ];
  buildInputs = [
    bashNonInteractive # Shebangs of logkeys-start.sh and logkeys-kill.sh
  ];

  postPatch = ''
    substituteInPlace src/Makefile.am --replace 'root' '$(id -u)'
    substituteInPlace configure.ac --replace '/dev/input' '/tmp'
    sed -i '/chmod u+s/d' src/Makefile.am

    # Host ps and dumpkeys, which configure would look up in PATH
    substituteInPlace configure.ac \
      --replace-fail '`which ps`' '${lib.getExe' procps "ps"}' \
      --replace-fail '`which dumpkeys`' '${lib.getExe' kbd "dumpkeys"}'
  '';

  # Skip the PATH checks for ps and dumpkeys
  configureFlags = [
    "FOUND_PS=yes"
    "FOUND_DUMPKEYS=yes"
  ];

  preConfigure = "./autogen.sh";

  passthru.tests.nixos = nixosTests.logkeys;

  meta = {
    description = "GNU/Linux keylogger that works";
    license = lib.licenses.gpl3;
    homepage = "https://github.com/kernc/logkeys";
    maintainers = with lib.maintainers; [
      mikoim
    ];
    platforms = lib.platforms.linux;
  };
}
