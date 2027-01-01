{
  buildPackages,
  gdbm,
  fetchFromGitLab,
  fetchpatch,
  autoconf,
  automake,
  flex,
  gettext,
  gnulib,
  groff,
  gzip,
  lib,
  libiconv,
  libiconvReal,
  libpipeline,
  libseccomp,
  libtool,
  makeWrapper,
  nix-update-script,
  nixosTests,
  pkg-config,
  stdenv,
  util-linuxMinimal,
  zlib,
  zstd,
}:

let
  libiconv' =
    if stdenv.hostPlatform.isDarwin || stdenv.hostPlatform.isFreeBSD then libiconvReal else libiconv;
in
stdenv.mkDerivation (finalAttrs: {
  pname = "man-db";
  version = "2.13.3";

  src = fetchFromGitLab {
    owner = "man-db";
    repo = "man-db";
    tag = finalAttrs.version;
    hash = "sha256-D1exPmBR/EOxOxrZ3g2FLnvvGJkn9RashixddqWKgfM=";
  };

  outputs = [
    "out"
    "doc"
  ];
  outputMan = "out"; # users will want `man man` to work

  strictDeps = true;
  nativeBuildInputs = [
    autoconf
    automake
    flex
    gettext
    groff
    libtool
    makeWrapper
    pkg-config
    zstd
  ];
  buildInputs = [
    libpipeline
    gdbm
    groff # (Yes, 'groff' is both native and build input)
    libiconv'
    zlib
  ]
  ++ lib.optionals (lib.meta.availableOn stdenv.hostPlatform libseccomp) [ libseccomp ];
  nativeCheckInputs = [ libiconv' ]; # for 'iconv' binary; make very sure it matches buildinput libiconv

  patches = [
    ./systemwide-man-db-conf.patch

    # Preserve unterminated final lines in the zlib reader.
    # https://gitlab.com/man-db/man-db/-/merge_requests/25
    (fetchpatch {
      name = "preserve-unterminated-final-lines.patch";
      url = "https://gitlab.com/man-db/man-db/-/commit/81b381d0aff8fb3e033e4200ea52ac856d513351.patch";
      hash = "sha256-GmB/juLLEq9Dox4nytnp4yuev1EPcX3v28vHI9qZsTk=";
    })
  ];

  postPatch = ''
    # Remove all mandatory manpaths. Nixpkgs makes no requirements on
    # these directories existing.
    sed -i 's/^MANDATORY_MANPATH/# &/' src/man_db.conf.in

    # Add Nix-related manpaths
    echo "MANPATH_MAP	/nix/var/nix/profiles/default/bin	/nix/var/nix/profiles/default/share/man" >> src/man_db.conf.in

    # Add mandb locations for the above
    echo "MANDB_MAP	/nix/var/nix/profiles/default/share/man	/var/cache/man/nixpkgs" >> src/man_db.conf.in
  '';

  configureFlags = [
    "--disable-setuid"
    "--disable-cache-owner"
    "--localstatedir=/var"
    "--with-config-file=${placeholder "out"}/etc/man_db.conf"
    "--with-systemdtmpfilesdir=${placeholder "out"}/lib/tmpfiles.d"
    "--with-systemdsystemunitdir=${placeholder "out"}/lib/systemd/system"
    "--with-pager=less"
    "--with-sections=1 n l 8 3 0 2 5 4 9 6 7"
  ]
  ++ lib.optionals util-linuxMinimal.hasCol [
    "--with-col=${util-linuxMinimal}/bin/col"
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [
    "ac_cv_func__set_invalid_parameter_handler=no"
    "ac_cv_func_posix_fadvise=no"
    "ac_cv_func_mempcpy=no"
  ]
  ++ lib.optionals stdenv.hostPlatform.isFreeBSD [
    "--enable-mandirs="
  ];

  preConfigure = ''
    ./bootstrap --no-git --gnulib-srcdir=${gnulib} --gen
  '';

  postInstall = ''
    # apropos/whatis uses program name to decide whether to act like apropos or whatis
    # (multi-call binary). `apropos` is actually just a symlink to whatis. So we need to
    # make sure that we don't wrap symlinks (since that changes argv[0] to the -wrapped name)
    find "$out/bin" -type f | while read file; do
      wrapProgram "$file" \
        --prefix PATH : "${
          lib.makeBinPath [
            groff
            gzip
            zstd
          ]
        }"
    done
  '';

  disallowedReferences = lib.optionals (stdenv.hostPlatform != stdenv.buildPlatform) [
    buildPackages.groff
  ];

  enableParallelBuilding = true;

  doCheck =
    with stdenv.hostPlatform;
    !isMusl # iconv binary
    && !isDarwin;

  passthru = {
    tests = {
      nixos = nixosTests.man;
    };
    updateScript = nix-update-script { };
  };

  __structuredAttrs = true;

  meta = {
    homepage = "http://man-db.nongnu.org";
    description = "Implementation of the standard Unix documentation system accessed using the man command";
    license = lib.licenses.gpl2Plus;
    platforms = lib.platforms.unix;
    mainProgram = "man";
    maintainers = with lib.maintainers; [ mdaniels5757 ];
  };
})
