{
  lib,
  stdenv,
  fetchgit,
  fetchpatch,
  autoconf,
  automake,
  pkg-config,
  help2man,
  openssl,
  libuuid,
  gnu-efi,
  libbfd,
  util-linux,
  buildPackages,
  deterministic-host-uname,
  # help2man runs host executables
  withMan ? stdenv.buildPlatform.canExecute stdenv.hostPlatform,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "sbsigntool";
  version = "0.9.5";

  src = fetchgit {
    url = "https://git.kernel.org/pub/scm/linux/kernel/git/jejb/sbsigntools.git";
    rev = "v${finalAttrs.version}";
    hash = "sha256-5DInWgl1gThjjfGOsts1H1s1GbMCkd0gjbmG3gA3Fhg=";
  };

  patches = [
    ./autoconf.patch
    # engines are removed in openssl 4.
    (fetchpatch {
      name = "revert-engine-support.patch";
      url = "https://src.fedoraproject.org/rpms/sbsigntools/raw/a915f6a1d3349412fe604a8acc666a0234deac21/f/sbsigntools-no-openssl-engines.patch";
      hash = "sha256-aphF8kP+a+85GKFCiYeRmJDPf+fvg5TZVYSI9V5vTO8=";
    })
  ];

  prePatch = "patchShebangs .";

  nativeBuildInputs = [
    autoconf
    automake
    pkg-config
    help2man
    util-linux # for getopt used by create-ccan-tree
    deterministic-host-uname # build system incorrectly uses uname to determine host CPU
  ];
  buildInputs = [
    openssl
    libuuid
    libbfd
    gnu-efi
  ];

  preConfigure = ''
    substituteInPlace configure.ac --replace-fail "@@NIX_GNUEFI@@" "${gnu-efi}"

    CC=${lib.getExe buildPackages.stdenv.cc} lib/ccan.git/tools/create-ccan-tree --build-type=automake lib/ccan "talloc read_write_all build_assert array_size endian"
    touch AUTHORS
    touch ChangeLog

    echo "SUBDIRS = lib/ccan src ${lib.optionalString withMan "docs"}" > Makefile.am

    aclocal
    autoheader
    autoconf
    automake --add-missing -Wno-portability
  '';

  # GCC 16's unused variable analysis is more advanced, leading to a build
  # failure since sbsigntool builds with -Wno-error.
  configureFlags = [ "CFLAGS=-Wno-error=unused-but-set-variable" ];

  makeFlags = [
    "AR=${stdenv.cc.targetPrefix}ar"
  ];

  meta = {
    description = "Tools for maintaining UEFI signature databases";
    homepage = "https://git.kernel.org/pub/scm/linux/kernel/git/jejb/sbsigntools.git";
    maintainers = with lib.maintainers; [
      hmenke
      raitobezarius
    ];
    platforms = [
      "x86_64-linux"
      "aarch64-linux"
      "loongarch64-linux"
      "riscv64-linux"
    ]; # Broken on i686
    license = lib.licenses.gpl3;
  };
})
