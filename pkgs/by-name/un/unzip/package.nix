{
  lib,
  stdenv,
  fetchurl,
  fetchzip,
  bzip2,
  bashNonInteractive,
  enableNLS ? false,
  libnatspec,
}:

let
  # Debian Sources drops superseded unstable revisions.
  debian = (fetchzip.override { withUnzip = false; }) {
    url = "https://snapshot.debian.org/archive/debian/20260810T202458Z/pool/main/u/unzip/unzip_6.0-31.debian.tar.xz";
    hash = "sha256-+cbTlv5BR5HPH3LbND5Dlr1hc7X/S0eC0vdVBZtQHN8=";
  };
in
stdenv.mkDerivation (finalAttrs: {
  pname = "unzip";
  version = "6.0";

  src = fetchurl {
    url = "mirror://sourceforge/infozip/unzip${lib.replaceString "." "" finalAttrs.version}.tar.gz";
    hash = "sha256-A22WmRZG0ESe0KqVLk++IbR2zplKvCduSdMOaGcIvTc=";
  };

  hardeningDisable = [
    "format"
    "strictflexarrays3"
  ];

  patchFlags = [
    "-p1"
    "-F3"
  ];

  patches = [
    ./CVE-2014-8139.diff
    ./CVE-2014-8140.diff
    ./CVE-2014-8141.diff
    ./CVE-2014-9636.diff
    ./CVE-2015-7696.diff
    ./CVE-2015-7697.diff
    "${debian}/patches/cve-2014-9913-unzip-buffer-overflow.patch"
    "${debian}/patches/cve-2016-9844-zipinfo-buffer-overflow.patch"
    ./CVE-2018-18384.patch
    ./dont-hardcode-cc.patch
    "${debian}/patches/cve-2018-1000035-unzip-buffer-overflow.patch"
    (fetchurl {
      url = "https://github.com/madler/unzip/commit/41beb477c5744bc396fa1162ee0c14218ec12213.patch";
      name = "CVE-2019-13232-1.patch";
      sha256 = "04jzd6chg9fw4l5zadkfsrfm5llrd7vhd1dgdjjd29nrvkrjyn14";
    })
    (fetchurl {
      url = "https://github.com/madler/unzip/commit/47b3ceae397d21bf822bc2ac73052a4b1daf8e1c.patch";
      name = "CVE-2019-13232-2.patch";
      sha256 = "0iy2wcjyvzwrjk02iszwcpg85fkjxs1bvb9isvdiywszav4yjs32";
    })
    (fetchurl {
      url = "https://github.com/madler/unzip/commit/6d351831be705cc26d897db44f878a978f4138fc.patch";
      name = "CVE-2019-13232-3.patch";
      sha256 = "1jvs7dkdqs97qnsqc6hk088alhv8j4c638k65dbib9chh40jd7pf";
    })
    "${debian}/patches/initialize-the-symlink-flag.patch"
    "${debian}/patches/cve-2022-0529-and-cve-2022-0530.patch"
    # Clang 16 makes implicit declarations an error by default for C99 and newer, causing the
    # configure script to fail to detect errno and the directory libraries on Darwin.
    ./implicit-declarations-fix.patch
    ./CVE-2021-4217.patch
    # The next two patches are prerequisites for can-2026-2034440.patch, but are
    # also useful in their own right.
    "${debian}/patches/fix-uid-gid-handling.patch" # https://bugs.debian.org/689212
    "${debian}/patches/restore-unix-timestamps-accurately.patch" # https://bugs.debian.org/842993
    # The three patches below patch this vulnerability:
    # https://www.debian.org/security/2026/dsa-6440
    "${debian}/patches/can-2026-2034440.patch" # https://bugs.debian.org/1142904
    "${debian}/patches/can-2026-2034443.patch" # https://bugs.debian.org/1142905
    "${debian}/patches/can-2026-2034442.patch" # https://bugs.debian.org/1142906
  ]
  ++ lib.optional enableNLS (fetchurl {
    url = "https://gitweb.gentoo.org/repo/gentoo.git/plain/app-arch/unzip/files/unzip-6.0-natspec.patch?id=56bd759df1d0c750a065b8c845e93d5dfa6b549d";
    name = "unzip-6.0-natspec.patch";
    sha256 = "67ab260ae6adf8e7c5eda2d1d7846929b43562943ec4aff629bd7018954058b1";
  });

  # gcc-15 uses c23 standard, which removed non-prototype function declarations.
  postPatch = ''
    sed -i '/localtime()/ d' unix/unxcfg.h
  '';

  nativeBuildInputs = [ bzip2 ];
  buildInputs = [
    bashNonInteractive # for zipgrep shebang
    bzip2
  ]
  ++ lib.optional enableNLS libnatspec;

  strictDeps = true;

  makefile = "unix/Makefile";

  env = {
    NIX_LDFLAGS = toString (
      [
        "-lbz2"
      ]
      ++ lib.optionals enableNLS [
        "-lnatspec"
      ]
    );
  };

  buildFlags = [
    "generic"
    "D_USE_BZ2=-DUSE_BZIP2"
    "L_BZ2=-lbz2"
  ]
  # `lchmod` is not available on Linux, so we remove it to fix "not supported" errors (when the zip file contains symlinks).
  # Alpine (musl) and Debian (glibc) also add this flag.
  ++ lib.optionals stdenv.hostPlatform.isLinux [ "LOCAL_UNZIP=-DNO_LCHMOD" ];

  preConfigure = ''
    sed -i -e 's@CF="-O3 -Wall -I. -DASM_CRC $(LOC)"@CF="-O3 -Wall -I. -DASM_CRC -DLARGEFILE_SOURCE -D_FILE_OFFSET_BITS=64 $(LOC)"@' unix/Makefile
  '';

  installFlags = [
    "prefix=${placeholder "out"}"
  ];

  setupHook = ./setup-hook.sh;

  __structuredAttrs = true;

  meta = {
    homepage = "http://www.info-zip.org";
    description = "Extraction utility for archives compressed in .zip format";
    license = lib.licenses.info-zip;
    platforms = lib.platforms.all;
    maintainers = with lib.maintainers; [ RossComputerGuy ];
    mainProgram = "unzip";
  };
})
