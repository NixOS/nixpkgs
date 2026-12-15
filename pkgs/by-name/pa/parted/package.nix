{
  lib,
  stdenv,
  fetchurl,
  pkg-config,
  lvm2,
  libuuid,
  gettext,
  readline,
  dosfstools,
  e2fsprogs,
  perl,
  python3,
  util-linux,
  check,
  testers,
  enableStatic ? stdenv.hostPlatform.isStatic,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "parted";
  version = "3.8";

  src = fetchurl {
    url = "mirror://gnu/parted/parted-${finalAttrs.version}.tar.xz";
    hash = "sha256-oreBH0ew3bH3sdCqRW98EnDacHCM4jHC/gVMcZnq+mM=";
  };

  outputs = [
    "out"
    "dev"
    "man"
    "info"
  ];

  postPatch = ''
    patchShebangs tests
  '';

  buildInputs = [
    libuuid
    readline
    gettext
    lvm2
  ];

  strictDeps = true;
  __structuredAttrs = true;

  nativeBuildInputs = [
    pkg-config
  ];
  configureFlags = lib.optional enableStatic "--enable-static";

  enableParallelBuilding = true;

  doCheck = !stdenv.hostPlatform.isMusl; # translation test
  checkInputs = [
    check
  ];
  nativeCheckInputs = [
    dosfstools
    e2fsprogs
    perl
    python3
    util-linux
  ];

  passthru.tests.pkg-config = testers.testMetaPkgConfig finalAttrs.finalPackage;

  meta = {
    description = "Create, destroy, resize, check, and copy partitions";

    longDescription = ''
      GNU Parted is an industrial-strength package for creating, destroying,
      resizing, checking and copying partitions, and the file systems on
      them.  This is useful for creating space for new operating systems,
      reorganising disk usage, copying data on hard disks and disk imaging.

      It contains a library, libparted, and a command-line frontend, parted,
      which also serves as a sample implementation and script backend.
    '';

    homepage = "https://www.gnu.org/software/parted/";
    license = lib.licenses.gpl3Plus;

    maintainers = with lib.maintainers; [
      kybe236
    ];
    pkgConfigModules = [
      "libparted"
      "libparted-fs-resize"
    ];

    # GNU Parted requires libuuid, which is part of util-linux-ng.
    platforms = lib.platforms.linux;
  };
})
