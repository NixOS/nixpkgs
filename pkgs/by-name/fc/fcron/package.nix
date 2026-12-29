# restart using 'killall -TERM fcron; fcron -b
# use convert-fcrontab to update fcrontab files

{
  lib,
  stdenv,
  fetchFromGitHub,
  fetchpatch2,
  autoreconfHook,
  perl,
  buildPackages,
  busybox,
  vim,
  docbook2x,
  docbook_sgml_dtd_41,
  dsssl,
  lynx,
  openjade,
  python3,
  pkgs,
  sendmailProgram ?
    if lib.meta.availableOn stdenv.hostPlatform busybox then "${busybox}/sbin/sendmail" else null,
  editorProgram ? if lib.meta.availableOn stdenv.hostPlatform vim then "${vim}/bin/vi" else null,
  nixosTests,
  nix-update-script,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "fcron";
  version = "3_4_1";

  src = fetchFromGitHub {
    owner = "yo8192";
    repo = "fcron";
    tag = "ver${finalAttrs.version}";
    sha256 = "sha256-OvYD9Cb1Kzt/rBZpO0Ahu7nmtRJHPH2gfYZSXZ6EFMY=";
  };

  # fcron-test-for-fdatasync.patch below modifies configure.in and config.h.in,
  # so configure needs to be rebuilt.
  nativeBuildInputs = [
    autoreconfHook
    docbook2x
    dsssl
    lynx
    openjade
    python3
  ];

  buildInputs = [ perl ];

  patches = [
    ./relative-fcronsighup.patch

    # Needed to build successfully on Darwin.
    # macOS has an fdatasync in its standard library, but doesn't declare it.
    # Apple Clang suppresses the resulting warning/error, but upstream Clang
    # doesn't. This patch tests for fdatasync support, and falls back to fsync.
    # Can be removed if <https://github.com/yo8192/fcron/pull/55> gets merged.
    (fetchpatch2 {
      name = "fcron-test-for-fdatasync.patch";
      url = "https://github.com/Rhys-T/fcron/commit/7382127f0c08b3e6b269ae4ee33eafe70f0993af.patch?full_index=1";
      hash = "sha256-cbexMYns7k7T1kQBoRdPfnKGeTQrmwxfwayJr2ryZwA=";
    })
  ];

  configureFlags = [
    (lib.withFeatureAs (sendmailProgram != null) "sendmail" sendmailProgram)
    (lib.withFeatureAs (editorProgram != null) "editor" editorProgram)
    (lib.withFeature false "bootinstall")
    "--localstatedir=/var"
    "--sysconfdir=/etc"
    "--with-rootname=root"
    "--with-rootgroup=root"
    "--with-db2man=${docbook2x}/bin/docbook2man"
    "--with-dsssl-dir=${dsssl}/share/sgml/docbook/dsssl-stylesheets"
  ]
  ++ lib.optionals (!(stdenv.buildPlatform.canExecute stdenv.hostPlatform)) [
    "ac_cv_func_memcmp_working=yes"
  ];

  # The GitHub source does not include prebuilt documentation.
  postPatch = ''
    substituteInPlace doc/Makefile.in \
      --replace-fail 'install-staged: doc-if-none clean' 'install-staged: doc-if-none' \
      --replace-fail '> /dev/null 2>&1 ;' ';'
  '';

  env.SGML_CATALOG_FILES = lib.concatStringsSep ":" [
    "${openjade}/share/sgml/openjade/catalog"
    "${docbook_sgml_dtd_41}/sgml/dtd/docbook-4.1/docbook.cat"
  ];

  # docbook2x's docbook2man expects SGML input.
  preBuild = ''
    makeFlagsArray+=("DB2MAN_BEFORE=docbook2man --sgml" "DB2MAN_AFTER=")
  '';

  installTargets = [ "install-staged" ]; # install does also try to change permissions of /etc/* files

  # fcron tries to install pid into system directory on install
  installFlags = [
    "ETC=."
    "PIDDIR=."
    "PIDFILE=fcron.pid"
    "REBOOT_LOCK=fcron.reboot"
    "FIFODIR=."
    "FIFOFILE=fcron.fifo"
    "FCRONTABS=."
  ];

  preConfigure = ''
    substituteInPlace configure script/* \
      --replace-fail '/usr/bin/env perl' '${lib.getExe buildPackages.perl}'

    # Don't let fcron create the group fcron, nix(os) should do this
    substituteInPlace script/user-group \
      --replace-fail '# Check if the user and group given in arguments' 'exit 0'

    # --with-bootinstall=no shoud do this, didn't work. So just exit the script before doing anything
    substituteInPlace script/boot-install \
      --replace-fail '# Install fcron under SysV system.' 'exit 0'

    # also don't use chown or chgrp for documentation (or whatever) when installing
    find -type f | xargs sed -i -e 's@^\(\s\)*chown@\1:@' -e 's@^\(\s\)*chgrp@\1:@'
  '';

  passthru = {
    services.default = {
      imports = [ (lib.modules.importApply ./service.nix { inherit pkgs; }) ];
      fcron.package = lib.mkDefault finalAttrs.finalPackage;
    };
    tests.nixos = nixosTests.fcron;
    updateScript = nix-update-script {
      extraArgs = [
        "--version-regex"
        "ver(.*)"
      ];
    };
  };

  meta = {
    description = "Command scheduler with extended capabilities over cron and anacron";
    homepage = "http://fcron.free.fr";
    license = lib.licenses.gpl2Plus;
    platforms = lib.platforms.all;
    maintainers = with lib.maintainers; [ guelakais ];
    mainProgram = "fcron";
  };
})
