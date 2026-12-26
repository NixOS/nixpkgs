{
  lib,
  stdenv,
  fetchurl,
  linux_latest,
  elfutils,
  python3,
  newt,
  slang,
  asciidoc,
  xmlto,
  makeWrapper,
  docbook-xsl-nons,
  docbook_xml_dtd_45,
  libxslt,
  flex,
  bison,
  pkg-config,
  libunwind,
  binutils-unwrapped,
  libiberty,
  audit,
  libopcodes,
  libpfm,
  libtraceevent,
  openssl,
  systemtap-unwrapped,
  numactl,
  zlib,
  babeltrace,
  withZstd ? true,
  zstd,
  withLibcap ? true,
  libcap,
  withPython ? true,
  withBpf ? true,
  linuxHeaders,
  buildPackages,
  runCommandCC,
}:
let
  binutilsWithZstd = binutils-unwrapped.override {
    zstdSupport = true;
    # the bootstrap-built binutils cannot resolve new inputs itself
    inherit pkg-config zstd;
  };

  d3-flame-graph-templates = stdenv.mkDerivation rec {
    pname = "d3-flame-graph-templates";
    version = "4.1.3";

    src = fetchurl {
      url = "https://registry.npmjs.org/d3-flame-graph/-/d3-flame-graph-${version}.tgz";
      sha256 = "sha256-W5/Vh5jarXUV224aIiTB2TnBFYT3naEIcG2945QjY8Q=";
    };

    installPhase = ''
      install -D -m 0755 -t $out/share/d3-flame-graph/ ./dist/templates/*
    '';

    meta.license = lib.licenses.asl20;
  };
in

stdenv.mkDerivation {
  pname = "perf-linux";
  inherit (linux_latest) version src;

  strictDeps = true;

  depsBuildBuild = [
    buildPackages.stdenv.cc
  ]
  ++ lib.optional withBpf buildPackages.llvmPackages.clang-unwrapped;

  postPatch = ''
    # Linux scripts
    patchShebangs scripts
    patchShebangs tools/perf/check-headers.sh
    # perf-specific scripts
    patchShebangs tools/perf/pmu-events
    cd tools/perf

    for x in util/build-id.c util/dso.c; do
      substituteInPlace $x --replace /usr/lib/debug /run/current-system/sw/lib/debug
    done

    substituteInPlace python/flamegraph.py \
      --replace "/usr/share/d3-flame-graph/d3-flamegraph-base.html" \
      "${d3-flame-graph-templates}/share/d3-flame-graph/d3-flamegraph-base.html"

    patchShebangs pmu-events/jevents.py
  '';

  makeFlags = [
    "prefix=$(out)"
    "WERROR=0"
    "ASCIIDOC8=1"
    "ARCH=${stdenv.hostPlatform.linuxArch}"
    "CROSS_COMPILE=${stdenv.cc.targetPrefix}"
    "NO_GTK2=1"
  ]
  ++ lib.optional (!withZstd) "NO_LIBZSTD=1"
  ++ lib.optional (!withLibcap) "NO_LIBCAP=1"
  ++ lib.optional (!withPython) "NO_LIBPYTHON=1";

  hardeningDisable = [ "format" ];

  # perf refers both to newt and slang
  nativeBuildInputs = [
    asciidoc
    xmlto
    docbook-xsl-nons
    docbook_xml_dtd_45
    libxslt
    flex
    bison
    libiberty
    audit
    makeWrapper
    pkg-config
    python3
  ];

  buildInputs = [
    elfutils
    newt
    slang
    libtraceevent
    libunwind
    zlib
    openssl
    numactl
    babeltrace
    libopcodes
    libpfm
  ]
  ++ lib.optional (lib.meta.availableOn stdenv.hostPlatform systemtap-unwrapped) systemtap-unwrapped
  ++ lib.optional withZstd zstd
  ++ lib.optional withLibcap libcap
  ++ lib.optionals withPython [
    python3
    python3.pkgs.setuptools
  ];

  env = {
    NIX_CFLAGS_COMPILE = toString [
      "-Wno-error=cpp"
      "-Wno-error=bool-compare"
      "-Wno-error=deprecated-declarations"
      "-Wno-error=stringop-truncation"
    ];
  }
  // lib.optionalAttrs withBpf {
    EXTRA_BPF_FLAGS = "-I${linuxHeaders}/include";
  };

  doCheck = false; # requires "sparse"

  installTargets = [
    "install-tools" # don't install tests, as those depend on perl
    "install-man"
  ];

  # TODO: Add completions based on perf-completion.sh
  postInstall = ''
    # Same as perf. Remove.
    rm -f $out/bin/trace
  '';

  separateDebugInfo = true;

  preFixup = ''
    # Pull in 'objdump' into PATH to make annotations work.
    # The embedded Python interpreter will search PATH to calculate the Python path configuration(Should be fixed by upstream).
    # Add python.interpreter to PATH for now.
    wrapProgram $out/bin/perf \
      --prefix PATH : ${
        lib.makeBinPath (
          [
            binutilsWithZstd
          ]
          ++ lib.optional withPython python3
        )
      }
  '';

  passthru.tests.zstd-debug-sections = runCommandCC "perf-zstd-debug-sections" { } ''
    echo 'int main(void) { return 0; }' > test.c
    $CC -g -o test test.c
    ${binutilsWithZstd}/bin/objcopy --compress-debug-sections=zstd test
    main_addr=$(${binutilsWithZstd}/bin/nm test | awk '$3 == "main" { print $1 }')
    ${binutilsWithZstd}/bin/addr2line -e test "$main_addr" | grep -q test.c
    touch $out
  '';

  meta = {
    homepage = "https://perf.wiki.kernel.org/";
    description = "Linux tools to profile with performance counters";
    mainProgram = "perf";
    maintainers = with lib.maintainers; [ tobim ];
    platforms = lib.platforms.linux;
    inherit (linux_latest.meta) license;
  };
}
