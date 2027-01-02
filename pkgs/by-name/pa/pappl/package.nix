{
  lib,
  stdenv,
  fetchFromGitHub,
  fetchpatch,
  avahi,
  cups,
  gnutls,
  libjpeg,
  libpng,
  libusb1,
  openssl,
  pkg-config,
  withPAMSupport ? true,
  pam,
  zlib,
}:
stdenv.mkDerivation (finalAttrs: {
  pname = "pappl";
  version = "1.4.13";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "michaelrsweet";
    repo = "pappl";
    tag = "v${finalAttrs.version}";
    hash = "sha256-ph3QiyVphcv6FRLXZ2uTXelOmzxDLtHGGYcJaDFNxiI=";
  };

  patches = [
    # <https://github.com/NixOS/nixpkgs/issues/599327>
    (fetchpatch {
      name = "CVE-2026-144438.patch";
      url = "https://github.com/michaelrsweet/pappl/commit/3f647f7cadb59083d714d122182ca52da4165d18.patch";
      includes = [ "pappl/job-filter.c" ];
      hash = "sha256-wkfsCJoFc5RRZMHpl4i59tgsqjHyX3vrOyKcV1A8Kyo=";
    })

    # Required for images without resolution metadata.
    (fetchpatch {
      name = "pappl-nonzero-ppi.patch";
      url = "https://github.com/michaelrsweet/pappl/commit/ecd8285d899c54766e35b2ae9a98a38c05e3ba2a.patch";
      hash = "sha256-ujXgWd+J7TYoR9V/Hf3aSM6CoyVNHSpozy8yXe8v9nA=";
    })
  ];

  postPatch = lib.optionalString finalAttrs.doCheck ''
    # Exercise IPP over loopback without relying on the build host's hostname.
    substituteInPlace testsuite/testpappl.c \
      --replace-fail 'papplSystemAddListeners(system, NULL);' 'if (!papplSystemAddListeners(system, "127.0.0.1")) return (1);' \
      --replace-fail 'connect_to_printer(system, true,' 'connect_to_printer(system, false,' \
      --replace-fail '  _papplSystemStatusUI(system);' ""
  '';

  outputs = [
    "out"
    "dev"
  ];

  nativeBuildInputs = [
    pkg-config
  ];

  buildInputs = [
    cups
    libjpeg
    libpng
    libusb1
    zlib
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [
    avahi
    gnutls
  ]
  ++ lib.optional stdenv.hostPlatform.isDarwin openssl
  ++ lib.optional withPAMSupport pam;

  # PAPPL defaults to universal binaries, but Nix dependencies are single-arch.
  configureFlags = lib.optional stdenv.hostPlatform.isDarwin "OPTIM=-arch ${stdenv.hostPlatform.darwinArch}";

  doCheck = true;
  __darwinAllowLocalNetworking = stdenv.hostPlatform.isDarwin && finalAttrs.doCheck;

  doInstallCheck = true;
  installCheckPhase = ''
    # pappl-makeresheader takes filenames, not --help.
    printf 'PAPPL resource\n' > install-check.txt
    "$out/bin/pappl-makeresheader" install-check.txt > install-check.h
    printf '%s\n' \
      '/* install-check.txt */' \
      'static const char * const install_check_txt =' \
      '"PAPPL resource\n"' \
      ';' | diff -u - install-check.h
  '';

  enableParallelBuilding = true;

  meta = {
    description = "C-based framework/library for developing CUPS Printer Applications";
    changelog = "https://github.com/michaelrsweet/pappl/blob/v${finalAttrs.version}/CHANGES.md";
    mainProgram = "pappl-makeresheader";
    homepage = "https://github.com/michaelrsweet/pappl";
    license = lib.licenses.asl20;
    platforms = lib.platforms.linux ++ lib.platforms.darwin;
    # FIXME: The upstream CVE fix requires long to be wider than int.
    broken = stdenv.hostPlatform.is32bit;
    maintainers = [ lib.maintainers.NotAShelf ];
  };
})
