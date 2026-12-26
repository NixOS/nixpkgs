{
  lib,
  buildPlatform,
  hostPlatform,
  targetPlatform,
  fetchurl,
  bash,
  gcc-buildbuild,
  gcc,
  binutils,
  gnumake,
  gnupatch,
  gnused,
  gnugrep,
  gawk,
  diffutils,
  findutils,
  gnutar,
  xz,
}:
let
  inherit (import ./common.nix { inherit lib; }) meta;
  pname = "binutils-static";
  version = "2.46.1";

  src = fetchurl {
    url = "mirror://gnu/binutils/binutils-${version}.tar.xz";
    hash = "sha256-4SenCcuiTHbeiTbLcIPddo8ozTfrAQSS4vGbcesSlOQ=";
  };

  patches = [
    # Make binutils output deterministic by default.
    ./deterministic.patch
  ];

  configureFlags = [
    # otherwise the binary links dynamically and pulls gcc into the closure
    "LDFLAGS=--static"
    "--prefix=${placeholder "out"}"
    "--build=${buildPlatform.config}"
    "--host=${hostPlatform.config}"
    "--target=${targetPlatform.config}"

    "--disable-dependency-tracking"
    "--disable-nls"

    "--enable-deterministic-archives"
    # depends on bison
    "--disable-gprofng"
    # unused downstream
    "--disable-gprof"

    # Turn on --enable-new-dtags by default to make the linker set
    # RUNPATH instead of RPATH on binaries.  This is important because
    # RUNPATH can be overridden using LD_LIBRARY_PATH at runtime.
    # Also, set sysroot. This has the undocumented effect that a cross-
    # linker will search the RUNPATH of dependency .so's, matching a
    # native linker's behavior with or without a sysroot configured.
    "--enable-new-dtags"
    "--with-sysroot=/"

    # By default binutils searches $libdir for libraries. This brings in
    # libbfd and libopcodes into a default visibility. Drop default lib
    # path to force users to declare their use of these libraries.
    "--with-lib-path=:"
    "--disable-gold"
    # unused in the bootstrap path and removed from the output
    "--disable-libctf"
    "--disable-plugins"
  ]
  ++ lib.optional hostPlatform.isGnu "CFLAGS=\"-Wno-discarded-qualifiers -g -O2\"";
in
bash.runCommand "${pname}-${version}"
  {
    inherit pname version meta;

    nativeBuildInputs = [
      gcc
      gcc-buildbuild
      binutils
      gnumake
      gnupatch
      gnused
      gnugrep
      gawk
      diffutils
      findutils
      gnutar
      xz
    ];

    passthru.tests.get-version =
      result:
      bash.runCommand "${pname}-get-version-${version}" { } ''
        ${result}/bin/ld --version
        ${result}/${hostPlatform.config}/bin/ld --version
        mkdir $out
      '';
  }
  ''
    # Unpack
    tar xf ${src}
    cd binutils-${version}

    # Patch
    ${lib.concatMapStringsSep "\n" (f: "patch -Np1 -i ${f}") patches}

    # Configure
    bash ./configure ${lib.concatStringsSep " " configureFlags}

    # Build
    make -j $NIX_BUILD_CORES

    # Install
    # strip to remove build dependency store path references
    make -j $NIX_BUILD_CORES install-strip

    # gprof/addr2line/elfedit + man pages are unused downstream.
    rm -f $out/bin/gprof $out/bin/addr2line $out/bin/elfedit
    rm -rf $out/include $out/lib $out/share

    # The target-prefixed tools duplicate the unprefixed tools byte-for-byte.
    # Keep the conventional target-prefixed paths, but make them symlinks.
    targetBin=$out/${hostPlatform.config}/bin
    if [ -d "$targetBin" ]; then
      for tool in ar as ld ld.bfd nm objcopy objdump ranlib readelf strip; do
        if [ -e "$targetBin/$tool" ] && cmp -s "$out/bin/$tool" "$targetBin/$tool"; then
          rm "$targetBin/$tool"
          ln -s ../../bin/$tool "$targetBin/$tool"
        fi
      done
    fi
  ''
