{
  lib,
  fetchGuixPatch,
  fetchurl,
  gcc13Stdenv,
  symlinkJoin,
  # Bootstrap chain
  ant-bootstrap,
  classpath-devel,
  ecj4-javac-wrapper,
  jamvm-with-ecj4,
  # Build tools
  bash,
  binutils-unwrapped,
  coreutils,
  cpio,
  diffutils,
  fastjar,
  file,
  findutils,
  gawk,
  gnugrep,
  gnused,
  gnutar,
  libxslt,
  perl,
  pkg-config,
  procps,
  unzip,
  which,
  zip,
  # Libraries
  alsa-lib,
  cups,
  fontconfig,
  freetype,
  giflib,
  glib,
  krb5,
  lcms2,
  libjpeg,
  libpng,
  libx11,
  libxcomposite,
  libxext,
  libxi,
  libxinerama,
  libxrender,
  libxt,
  libxtst,
  nspr,
  nss,
  pcsclite,
  zlib,
  # Accepted so this can be openjdk8's jdk-bootstrap, whose generic.nix calls
  # `.override { gtkSupport; regenerateCacerts; }`. Neither applies here.
  gtkSupport ? false,
  regenerateCacerts ? false,
}:
let
  # GCC 14 miscompiles langtools
  # java.lang.AbstractMethodError: java.lang.Throwable.toString()
  stdenv = gcc13Stdenv;

  version = "2.6.13";

  # OpenJDK component tarballs
  drop =
    name: sha256:
    fetchurl {
      name = "icedtea7-${version}-${name}.tar.bz2";
      url = "http://icedtea.classpath.org/download/drops/icedtea7/${version}/${name}.tar.bz2";
      inherit sha256;
    };
  drops = {
    corba = drop "corba" "050gv2jbg1pi6qkn8w18bwpbklfa5b0kymjvan9pncddbj8m84fz";
    jaxp = drop "jaxp" "1k6yldwnxfzdg5926r1nlfv8d1r1j7rlp2nkz6gqh05vgyamnfhl";
    jaxws = drop "jaxws" "110j7jlz47x2gg6f7653x12mssan5kvj9l9h1m1c8c92drfxbqyk";
    jdk = drop "jdk" "0d1mca38ksxvdskp9im3pp7fdijhj1n3lwq9w13r9s4v3qyskgdd";
    langtools = drop "langtools" "0nq5236fzxn3p6x8cgncl56mzcmsj07q9gymysnws4c8byc6n0qj";
    hotspot = drop "hotspot" "17bdv39n4lh8l5737c96f3xgamx4y305m067p01cywgp7zaddqws";
  };
  openjdkSrc = drop "openjdk" "0l34ikyf62hbzlf9032alzkkqvf7bpmckz4gvirvph755w7gka8l";

  # Applied with -p1 from the root of the named drop
  dropPatches = {
    jdk = [
      (fetchGuixPatch "jdk-currency-time-bomb.patch" "sha256-rj26N/PcwFQPqyX1x2dodYszY8A6vACSgmLZTwRo+mo=")
    ];
    hotspot = [
      (fetchGuixPatch "icedtea-7-hotspot-aarch64-use-c++98.patch" "sha256-UqyOgUC0UoWx7piiAug1YfbV3tBPqr8V+OqIydNvKY8=")
      (fetchGuixPatch "icedtea-7-hotspot-pointer-comparison.patch" "sha256-fID5U3N/T4nkIEhplQTf9JYfPoUsWTJd+6ngsrt16cs=")
    ];
  };

  # OpenJDK makefiles look up tools as $(UNIXCOMMAND_PATH)foo and
  # $(USRBIN_PATH)foo (/bin/ and /usr/bin/ by default).
  # These both point at one directory holding everything they need, rather than
  # patching each tool.
  buildTools = symlinkJoin {
    name = "icedtea-build-tools";
    paths = [
      bash
      binutils-unwrapped
      coreutils
      cpio
      diffutils
      file
      findutils
      gawk
      gnugrep
      gnused
      gnutar
      unzip
      which
      zip
      (lib.getBin stdenv.cc.libc) # ldd
    ];
  };

  arch =
    {
      x86_64-linux = "amd64";
      i686-linux = "i386";
      aarch64-linux = "aarch64";
      powerpc64le-linux = "ppc64le";
    }
    .${stdenv.hostPlatform.system}
      or (throw "icedtea-7: unsupported system ${stdenv.hostPlatform.system}");
in
stdenv.mkDerivation (finalAttrs: {
  pname = "icedtea";
  inherit version;

  src = fetchurl {
    url = "http://icedtea.wildebeest.org/download/source/icedtea-${version}.tar.xz";
    sha256 = "1w331rdqx1dcx2xb0fmjmrkdc71xqn20fxsgw8by4xhiblh88khh";
  };

  postUnpack = ''
    mkdir "$sourceRoot/openjdk.src"
    tar xf ${openjdkSrc} -C "$sourceRoot/openjdk.src" --strip-components=1
    ${lib.concatMapAttrsStringSep "\n" (name: tarball: ''
      mkdir "$sourceRoot/openjdk.src/${name}"
      tar xf ${tarball} -C "$sourceRoot/openjdk.src/${name}" --strip-components=1
    '') drops}
  '';

  # All those substituteInPlace calls could probably be patches.
  postPatch = ''
    ${lib.concatMapAttrsStringSep "\n" (
      name: patches: lib.concatMapStringsSep "\n" (p: "patch -p1 -d openjdk.src/${name} < ${p}") patches
    ) dropPatches}

    # Avoid build host info leakage
    substituteInPlace Makefile.in \
      --replace-fail 'DISTRIBUTION_ID="$(DIST_ID)"' 'DISTRIBUTION_ID="\"nixpkgs\""'

    # GNU Classpath has no rt.jar, but JamVM ships glibj.zip as one
    substituteInPlace Makefile.in \
      --replace-fail '$(SYSTEM_JDK_DIR)/jre/lib/rt.jar' '${jamvm-with-ecj4}/lib/rt.jar'

    # Bitrot
    substituteInPlace patches/boot/revert-6973616.patch openjdk.src/jdk/make/common/shared/Defs-versions.gmk \
      --replace-fail "REQUIRED_FREETYPE_VERSION = 2.2.1" "REQUIRED_FREETYPE_VERSION = 2.10.1"
    substituteInPlace configure openjdk.src/jdk/src/solaris/native/sun/nio/fs/LinuxNativeDispatcher.c \
      --replace-fail "attr/xattr.h" "sys/xattr.h"
    substituteInPlace openjdk.src/jdk/src/solaris/native/java/net/PlainSocketImpl.c \
      openjdk.src/jdk/src/solaris/native/java/net/PlainDatagramSocketImpl.c \
      --replace-fail "#include <sys/sysctl.h>" "#include <linux/sysctl.h>"
    substituteInPlace openjdk.src/jdk/make/common/Defs-linux.gmk \
      --replace-fail "CFLAGS_COMMON   = -fno-strict-aliasing" \
      "CFLAGS_COMMON   = -fno-strict-aliasing -fcommon -Wno-error=implicit-function-declaration -Wno-error=implicit-int -Wno-error=incompatible-pointer-types -Wno-error=int-conversion"

    # GCC miscompiles jsum() in dump.cpp ("31 * h" ends up 0x8000000000000000)
    substituteInPlace openjdk.src/hotspot/make/linux/makefiles/gcc.make \
      --replace-fail "OPT_CFLAGS/NOOPT=-O0" $'OPT_CFLAGS/NOOPT=-O0\nOPT_CFLAGS/dump.o += -O0'

    # Hard-coded paths
    substituteInPlace openjdk.src/jdk/make/common/shared/Defs-utils.gmk \
      openjdk.src/corba/make/common/shared/Defs-utils.gmk \
      --replace-fail "ECHO           = /bin/echo -e" "ECHO           = ${coreutils}/bin/echo -e"
    substituteInPlace openjdk.src/jdk/make/common/shared/Sanity.gmk \
      --replace-fail "ALSA_INCLUDE=/usr/include/alsa/version.h" "ALSA_INCLUDE=${lib.getDev alsa-lib}/include/alsa/version.h"
    substituteInPlace openjdk.src/jdk/make/sun/awt/mawt.gmk \
      --replace-fail '$(firstword $(wildcard $(OPENWIN_HOME)/include/X11/extensions) \' \
      '${lib.getDev libxrender}/include/X11/extensions -I${lib.getDev libxtst}/include/X11/extensions -I${lib.getDev libxinerama}/include/X11/extensions \' \
      --replace-fail '$(wildcard /usr/include/X11/extensions))' ""
  '';

  nativeBuildInputs = [
    ant-bootstrap
    classpath-devel # gjavah, gjar
    cpio
    ecj4-javac-wrapper
    fastjar # only for configure, build uses gjar
    file
    jamvm-with-ecj4
    libxslt # xsltproc
    perl
    pkg-config
    procps # free
    unzip
    which
    zip
  ];

  buildInputs = [
    alsa-lib
    cups
    fontconfig
    freetype
    giflib
    glib # GIO
    krb5
    lcms2
    libjpeg
    libpng
    libx11
    libxcomposite
    libxext
    libxi
    libxinerama
    libxrender
    libxt
    libxtst
    nspr
    nss
    pcsclite
    zlib
  ];

  # Ensures Classpath's tools.zip classes are found next to rt.jar
  preConfigure = ''
    export CLASSPATH=${jamvm-with-ecj4}/lib/rt.jar:${classpath-devel}/share/classpath/tools.zip
    export JAVACFLAGS="-cp $CLASSPATH"
    configureFlagsArray+=("--with-parallel-jobs=$NIX_BUILD_CORES")
  '';

  configureFlags = [
    "--disable-system-sctp"
    "--enable-system-pcsc"
    "--enable-system-lcms"
    # gtk2 is marked broken
    # the GTK look and feel dlopen()s it instead
    "--disable-system-gtk"
    "--enable-bootstrap"
    "--enable-nss"
    "--without-rhino"
    "--disable-docs"
    "--disable-downloading"
    "--disable-tests"
    "--with-openjdk-src-dir=./openjdk.src"
    "--with-ecj=${lib.getExe ecj4-javac-wrapper}"
    "--with-jdk-home=${classpath-devel}"
    "--with-java=${lib.getExe jamvm-with-ecj4}"
    "--with-jar=${classpath-devel}/bin/gjar"
  ];

  env = {
    ALT_UNIXCOMMAND_PATH = "${buildTools}/bin";
    ALT_USRBIN_PATH = "${buildTools}/bin";
    ALT_DEVTOOLS_PATH = "${buildTools}/bin";
    ALT_COMPILER_PATH = "${stdenv.cc}/bin";
    ALT_OBJCOPY = "${binutils-unwrapped}/bin/objcopy";
    ALT_CUPS_HEADERS_PATH = "${lib.getDev cups}/include";
    ALT_FREETYPE_HEADERS_PATH = "${lib.getDev freetype}/include";
    ALT_FREETYPE_LIB_PATH = "${lib.getLib freetype}/lib";
    # Allow building on any kernel version
    DISABLE_HOTSPOT_OS_VERSION_CHECK = "ok";
    # configure insists on wget even with --disable-downloading; nothing runs it
    WGET = "${coreutils}/bin/false";
    NIX_CFLAGS_COMPILE = lib.concatMapStringsSep " " (p: "-I${lib.getDev p}/include/X11/extensions") [
      libxcomposite
      libxrender
      libxtst
      libxinerama
    ];
  };

  # Native jre/lib libs carry full debug info that references the whole build
  # closure.
  # stdenv only strips lib/ and bin/
  stripDebugList = [
    "bin"
    "lib"
    "jre/bin"
    "jre/lib"
  ];

  enableParallelBuilding = false; # IcedTea has its own parallelism
  # Should not be enabled. Causes many known failures with hotspot and langtool
  doCheck = false;

  installPhase = ''
    runHook preInstall

    cp -r openjdk.build/j2sdk-image $out
    # Libs in lib/<arch> link to libjvm.so, which lives in server/
    ln -s server/libjvm.so $out/jre/lib/${arch}/libjvm.so
    # Not needed to bootstrap, and their unstripped libs reference GCC and glibc-dev
    rm -r $out/demo $out/sample

    runHook postInstall
  '';

  # libj2krb5.so gets JamVM's lib/ (which also has a libjvm.so) in its RPATH
  # from the build environment; point it at our own libjvm.so instead
  postFixup = ''
    lib=$out/jre/lib/${arch}/libj2krb5.so
    patchelf --set-rpath "$(patchelf --print-rpath "$lib" | sed 's|${jamvm-with-ecj4}/lib|$ORIGIN|')" "$lib"
  '';

  # The bootstrap JVM and class library must not leak into the result
  disallowedReferences = [
    classpath-devel
    ecj4-javac-wrapper
    jamvm-with-ecj4
  ];

  passthru.home = finalAttrs.finalPackage;

  meta = {
    description = "OpenJDK 7 built with the IcedTea build harness";
    homepage = "https://icedtea.classpath.org";
    license = lib.licenses.gpl2Classpath;
    maintainers = [ ];
    platforms = lib.attrNames {
      x86_64-linux = null;
      i686-linux = null;
      aarch64-linux = null;
      powerpc64le-linux = null;
    };
    mainProgram = "java";
  };
})
