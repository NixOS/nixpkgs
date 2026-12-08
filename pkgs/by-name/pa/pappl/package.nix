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
  pkg-config,
  withPAMSupport ? true,
  pam,
  zlib,
}:
stdenv.mkDerivation (finalAttrs: {
  pname = "pappl";
  version = "1.4.13";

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
  ++ lib.optionals (!stdenv.hostPlatform.isDarwin) [
    # upstream mentions these are not needed for Mac
    # see: https://github.com/michaelrsweet/pappl#requirements
    avahi
    gnutls
  ]
  ++ lib.optionals withPAMSupport [
    pam
  ];

  # testing requires some networking
  # doCheck = true;

  doInstallCheck = true;
  installCheckPhase = ''
    $out/bin/pappl-makeresheader --help
  '';

  enableParallelBuilding = true;

  meta = {
    description = "C-based framework/library for developing CUPS Printer Applications";
    changelog = "https://github.com/michaelrsweet/pappl/blob/v${finalAttrs.version}/CHANGES.md";
    mainProgram = "pappl-makeresheader";
    homepage = "https://github.com/michaelrsweet/pappl";
    license = lib.licenses.asl20;
    platforms = lib.platforms.linux; # should also work for darwin, but requires additional work
    # FIXME: The upstream CVE fix requires long to be wider than int.
    broken = stdenv.hostPlatform.is32bit;
    maintainers = [ lib.maintainers.NotAShelf ];
  };
})
