{
  lib,
  stdenv,
  fetchFromGitHub,
  autoreconfHook,
  pkg-config,
  docbook-xsl-nons,
  libxslt,
  docbook_xml_dtd_45,
  acl,
  attr,
  boost,
  btrfs-progs,
  coreutils,
  dbus,
  diffutils,
  e2fsprogs,
  libxml2,
  lvm2,
  pam,
  util-linux,
  json_c,
  jq,
  makeWrapper,
  nixosTests,
  ncurses,
  openssl,
  zlib,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "snapper";
  version = "0.13.2";

  src = fetchFromGitHub {
    owner = "openSUSE";
    repo = "snapper";
    tag = "v${finalAttrs.version}";
    hash = "sha256-1IeNSWedh3s9ACAKmN5rUhVWorDCE5tGjHZifmBZzUM=";
  };

  strictDeps = true;

  nativeBuildInputs = [
    autoreconfHook
    pkg-config
    docbook-xsl-nons
    libxslt
    docbook_xml_dtd_45
    makeWrapper
  ];
  buildInputs = [
    acl
    attr
    boost
    btrfs-progs
    dbus
    diffutils
    e2fsprogs
    libxml2
    lvm2
    pam
    util-linux
    json_c
    ncurses
    openssl
    zlib
  ];

  # Hard-coded root paths, hard-coded root paths everywhere...
  postPatch = ''
    for file in {client/installation-helper,client/systemd-helper,data,scripts,zypp-plugin,scripts/completion}/Makefile.am; do
      substituteInPlace $file \
        --replace-warn '$(DESTDIR)/usr' "$out" \
        --replace-warn "DESTDIR" "out" \
        --replace-warn "/usr" "$out"
    done
  '';

  configureFlags = [
    "--disable-ext4" # requires patched kernel & e2fsprogs
    "BTRFS_BIN=${btrfs-progs}/bin/btrfs"
    "DIFFBIN=${diffutils}/bin/diff"
    "RMBIN=${coreutils}/bin/rm"
  ];

  enableParallelBuilding = true;

  postInstall = ''
    rm -r $out/etc/cron.*
    patchShebangs $out/lib/zypp/plugins/commit/*
    substituteInPlace \
      "$out"/lib/pam_snapper/*.sh \
      "$out"/lib/systemd/system/*.service \
      "$out"/share/dbus-1/system-services/*.service \
      --replace-fail "/usr" "$out"
  '';

  postFixup = ''
    wrapProgram $out/bin/snapper-sync \
      --prefix PATH : "$out/bin:${
        lib.makeBinPath [
          coreutils
          jq
        ]
      }"
  '';

  passthru.tests.snapper = nixosTests.snapper;

  meta = {
    description = "Tool for Linux filesystem snapshot management";
    homepage = "http://snapper.io";
    license = lib.licenses.gpl2Only;
    mainProgram = "snapper";
    maintainers = [ lib.maintainers.booxter ];
    platforms = lib.platforms.linux;
  };
})
