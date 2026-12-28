{
  lib,
  callPackage,
  stdenv,
  buildPackages,
  fetchurl,
  which,
  autoconf,
  automake,
  flex,
  bison,
  perl,
  libkrb5,
  libxslt,
  docbook-xsl-nons,
  docbook_xml_dtd_43,
  libtool_2,
  nixosTests,
  withDevdoc ? false, # Extra developer documentation
  doxygen,
  dblatex,
  withNcurses ? false, # Extra ncurses utilities. Needed for debugging and monitoring.
  ncurses,
  withTsm ? false, # Tivoli Storage Manager Backup Client from IBM
  tsm-client,
}:

let
  inherit (import ./srcs.nix { inherit fetchurl; }) version srcs;
in
stdenv.mkDerivation {
  pname = "openafs";
  inherit version;

  outputs = [
    "out"
    "dev"
    "man"
    "doc"
  ]
  ++ lib.optional withDevdoc "devdoc";

  inherit srcs;
  patches = [
    ./bosserver.patch
    ./cross-build.patch
  ]
  ++ lib.optional withTsm ./tsmbac.patch;

  __structuredAttrs = true;
  strictDeps = true;

  depsBuildBuild = [ buildPackages.stdenv.cc ];
  nativeBuildInputs = [
    autoconf
    automake
    flex
    libxslt
    libtool_2
    perl
    which
    bison
  ]
  ++ lib.optionals withDevdoc [
    doxygen
    dblatex
  ];

  buildInputs = [ libkrb5 ] ++ lib.optional withNcurses ncurses;

  enableParallelBuilding = false;

  setOutputFlags = false;

  # Makefiles don't include install targets for all new shared libs, yet.
  dontDisableStatic = true;

  configureFlags = [
    "--with-krb5"
    "--sysconfdir=/etc"
    "--localstatedir=/var"
    "--disable-kernel-module"
    "--disable-fuse-client"
    "--with-docbook-stylesheets=${docbook-xsl-nons}/share/xml/docbook-xsl"
  ]
  ++ lib.optional withTsm "--enable-tivoli-tsm"
  ++ lib.optional (!withNcurses) "--disable-gtx";

  buildFlags = [ "all_nolibafs" ];

  preConfigure = ''
    patchShebangs .
    for i in ./doc/xml/{AdminGuide,QuickStartUnix,UserGuide}/*000.xml; do
      substituteInPlace "''${i}" --replace-fail "http://www.oasis-open.org/docbook/xml/4.3/docbookx.dtd" \
        "${docbook_xml_dtd_43}/xml/dtd/docbook/docbookx.dtd"
    done

    ./regen.sh
  ''
  + lib.optionalString withTsm ''
    export XBSA_CFLAGS="-Dxbsa -DNEW_XBSA -I${tsm-client}/opt/tivoli/tsm/client/api/bin64/sample -DXBSA_TSMLIB=\\\"${tsm-client}/lib64/libApiTSM64.so\\\""
  '';

  postBuild = ''
    for d in doc/xml/{AdminGuide,QuickStartUnix,UserGuide}; do
      make -C "''${d}" index.html
    done
  ''
  + lib.optionalString withDevdoc ''
    make dox
  '';

  postInstall = ''
    mkdir -p $doc/share/doc/openafs/{AdminGuide,QuickStartUnix,UserGuide}
    cp -r doc/txt README LICENSE $doc/share/doc/openafs
    for d in AdminGuide QuickStartUnix UserGuide ; do
      cp "doc/xml/''${d}"/*.html "$doc/share/doc/openafs/''${d}"
    done

    cp src/tools/dumpscan/{afsdump_dirlist,afsdump_extract,afsdump_scan,dumptool} $out/bin

    rm -r $out/lib/openafs
  ''
  + lib.optionalString withDevdoc ''
    mkdir -p $devdoc/share/devhelp/openafs/doxygen
    cp -r doc/{pdf,protocol} $devdoc/share/devhelp/openafs
    cp -r doc/doxygen/output/html $devdoc/share/devhelp/openafs/doxygen
  '';

  # remove forbidden references to $TMPDIR
  preFixup = ''
    for f in "$out"/bin/*; do
      if isELF "$f"; then
        patchelf --shrink-rpath --allowed-rpath-prefixes "$NIX_STORE" "$f"
      fi
    done
  '';

  passthru.cellservdb = callPackage ./cellservdb.nix { };

  passthru.tests = { inherit (nixosTests) openafs; };

  meta = {
    outputsToInstall = [
      "out"
      "doc"
      "man"
    ];
    description = "Open AFS client";
    homepage = "https://www.openafs.org";
    changelog = "https://www.openafs.org/dl/openafs/${version}/ChangeLog";
    license = lib.licenses.ipl10;
    platforms = lib.platforms.linux;
    maintainers = [
      lib.maintainers.andersk
      lib.maintainers.spacefrogg
    ];
  };
}
