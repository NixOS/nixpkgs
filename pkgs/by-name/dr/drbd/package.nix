{
  lib,
  stdenv,
  docbook_xml_dtd_44,
  docbook_xml_dtd_45,
  docbook-xsl-nons,
  asciidoctor,
  fetchurl,
  flex,
  kmod,
  libxslt,
  nixosTests,
  perl,
  perlPackages,
  systemd,
  keyutils,
  udevCheckHook,
  gettext,
  versionCheckHook,
  writeShellScriptBin,
  python3,

  # drbd-utils are compiled twice, once with forOCF = true to extract
  # its OCF definitions for use in the ocf-resource-agents derivation,
  # then again with forOCF = false, where the ocf-resource-agents is
  # provided as the OCF_ROOT.
  forOCF ? false,
  ocf-resource-agents,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "drbd";
  version = "9.34.0";

  src = fetchurl {
    url = "https://pkg.linbit.com/downloads/drbd/utils/drbd-utils-${finalAttrs.version}.tar.gz";
    hash = "sha256-cGPmRRBWtsUbGrKeGjMyETEobRGu6jy59JFFizymPas=";
  };

  nativeBuildInputs = [
    flex
    libxslt
    docbook-xsl-nons
    asciidoctor
    keyutils
    udevCheckHook
    gettext
    perl
    perlPackages.Po4a
  ];

  buildInputs = [
    gettext
  ];

  strictDeps = true;

  configureFlags = [
    "--libdir=${placeholder "out"}/lib"
    "--sbindir=${placeholder "out"}/bin"
    "--localstatedir=/var"
    "--sysconfdir=/etc"
    "--without-distro"
  ];

  makeFlags = [
    "SOURCE_DATE_EPOCH=1"
    "WANT_DRBD_REPRODUCIBLE_BUILD=1"
  ]
  ++ lib.optional (!forOCF) "OCF_ROOT=${ocf-resource-agents}/usr/lib/ocf}";

  installFlags = [
    "prefix="
    "DESTDIR=${placeholder "out"}"
    "localstatedir=/var"
    "DRBD_LIB_DIR=/var/lib"
    "INITDIR=/etc/init.d"
    "udevrulesdir=/etc/udev/rules.d"
    "sysconfdir=/etc"
    "sbindir=/bin"
    "datadir="
    "LIBDIR=/lib/drbd"
    "mandir=/share/man"
  ];

  postPatch = ''
    patchShebangs .
    substituteInPlace user/v84/drbdadm_usage_cnt.c \
      --replace-fail '"/lib/drbd");' \
                     '"${placeholder "out"}/lib/drbd");'
    substituteInPlace user/v9/drbdsetup_linux.c \
      --replace-fail 'ret = system("/sbin/modprobe drbd");' \
                     'ret = system("${kmod}/bin/modprobe drbd");'
    substituteInPlace user/v84/drbdsetup.c \
      --replace-fail 'system("/sbin/modprobe drbd")' \
                     'system("${kmod}/bin/modprobe drbd")'
    function patch_docbook45() {
      substituteInPlace $1 \
        --replace-fail "http://www.oasis-open.org/docbook/xml/4.5/docbookx.dtd" \
                       "${docbook_xml_dtd_45}/xml/dtd/docbook/docbookx.dtd"
    }
    patch_docbook45 documentation/v9/drbd.conf.xml.in
    patch_docbook45 documentation/v9/drbdsetup.xml.in
    patch_docbook45 documentation/v84/drbdsetup.xml
    patch_docbook45 documentation/v84/drbd.conf.xml
    substituteInPlace user/v9/drbdtool_common.c \
      --replace-fail 'add_component_to_path("/lib/drbd");' \
                     'add_component_to_path("${placeholder "out"}/lib/drbd");'
  '';

  preConfigure = ''
    export PATH=${systemd}/sbin:$PATH
  '';

  enableParallelBuilding = true;

  doInstallCheck = true;
  nativeInstallCheckInputs = [ versionCheckHook ];
  versionCheckProgram = [ "${placeholder "out"}/bin/drbdadm" ];
  versionCheckProgramArg = "--version";

  preFixup = ''
    # Don't pull in large dependencies for scripts, but also don't leave them impurely executable
    # Requires python, included in passthru instead
    chmod a-x $out/lib/drbd/tnf-drbd-fence.py
  '';

  passthru = {
    tests.drbd = nixosTests.drbd;

    tnf-drbd-fence =
      let
        python = python3.withPackages (ps: [
          ps.lxml
          ps.python-dateutil
        ]);
      in
      writeShellScriptBin "tnf-drbd-fence.py" ''
        exec ${python.interpreter} ${finalAttrs.finalPackage}/lib/drbd/tnf-drbd-fence.py "$@"
      '';
  };

  __structuredAttrs = true;

  meta = {
    homepage = "https://linbit.com/drbd/";
    description = "Distributed Replicated Block Device, a distributed storage system for Linux (userspace utilities)";
    license = lib.licenses.gpl2Plus;
    platforms = lib.platforms.linux;
    maintainers = with lib.maintainers; [
      ryantm
      astro
      birkb
    ];
    longDescription = ''
      DRBD is a software-based, shared-nothing, replicated storage solution
      mirroring the content of block devices (hard disks, partitions, logical volumes etc.) between hosts.
    '';
  };
})
