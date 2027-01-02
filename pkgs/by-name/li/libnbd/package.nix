{
  lib,
  stdenv,
  fetchurl,
  bash-completion,
  pkg-config,
  perl,
  bashNonInteractive,
  buildPythonBindings ? false,
  buildOcamlBindings ? false,
  disableFuse ? stdenv.hostPlatform.isDarwin,
  ocamlPackages,
  python3,
  libxml2,
  fuse3,
  gnutls,
  autoreconfHook,
  testers,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "libnbd";
  version = "1.22.5";

  src = fetchurl {
    url = "https://download.libguestfs.org/libnbd/${lib.versions.majorMinor finalAttrs.version}-stable/libnbd-${finalAttrs.version}.tar.gz";
    hash = "sha256-y/Ria/R8jC+Zu5bHnlqM7JozNzyt6i/Bu/4E5uFbbjw=";
  };

  nativeBuildInputs = [
    pkg-config
    gnutls # certtool, psktool
    perl
    autoreconfHook
  ]
  ++ lib.optionals buildPythonBindings [ python3 ]
  ++ lib.optionals buildOcamlBindings (
    with ocamlPackages;
    [
      findlib
      ocaml
    ]
  );

  buildInputs = [
    bashNonInteractive
    bash-completion
    gnutls
    libxml2
  ]
  ++ lib.optionals buildPythonBindings [ python3 ]
  ++ lib.optionals (!disableFuse) [ fuse3 ];

  strictDeps = true;

  postPatch = lib.optionalString buildOcamlBindings ''
    substituteInPlace ocaml/Makefile.am \
        --replace-fail '$(DESTDIR)$(OCAMLLIB)' '$(out)/lib/ocaml/${ocamlPackages.ocaml.version}/site-lib'
  '';

  configureFlags =
    lib.optionals buildPythonBindings [
      "--with-python-installdir=${placeholder "out"}/${python3.sitePackages}"
    ]
    ++ lib.optionals disableFuse [ "--disable-fuse" ];

  installFlags = [ "bashcompdir=$(out)/share/bash-completion/completions" ];

  postInstall = lib.optionalString buildPythonBindings ''
    LIBNBD_PYTHON_METADATA='${placeholder "out"}/${python3.sitePackages}/nbd-${finalAttrs.version}.dist-info/METADATA'
    install -Dm644 -T ${./libnbd-metadata} $LIBNBD_PYTHON_METADATA
    substituteInPlace $LIBNBD_PYTHON_METADATA \
      --replace-fail "@version@" "${finalAttrs.version}"
  '';

  passthru.tests.pkg-config = testers.testMetaPkgConfig finalAttrs.finalPackage;

  __structuredAttrs = true;

  meta = {
    homepage = "https://gitlab.com/nbdkit/libnbd";
    description = "Network Block Device client library in userspace";
    longDescription = ''
      NBD — Network Block Device — is a protocol for accessing Block Devices
      (hard disks and disk-like things) over a Network.  This is the NBD client
      library in userspace, a simple library for writing NBD clients.

      The key features are:
      - Synchronous API for ease of use.
      - Asynchronous API for writing non-blocking, multithreaded clients. You
        can mix both APIs freely.
      - High performance.
      - Minimal dependencies for the basic library.
      - Well-documented, stable API.
      - Bindings in several programming languages.
      - Shell (nbdsh) for command line and scripting.
    '';
    license = with lib.licenses; lgpl21Plus;
    maintainers = with lib.maintainers; [
      akshatagarwl
    ];
    platforms = with lib.platforms; linux ++ darwin;
    broken = buildOcamlBindings && !lib.versionAtLeast ocamlPackages.ocaml.version "4.05";
    pkgConfigModules = [ "libnbd" ];
  };
})
# TODO: package the 1.6-stable version too
# TODO: git version needs ocaml
# TODO: bindings for go
