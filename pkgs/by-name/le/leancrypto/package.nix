{
  lib,
  stdenv,
  buildPackages,
  fetchFromGitHub,
  fetchpatch,
  meson,
  ninja,
  doxygen,
  jq,
  openssl,
  # cert generators depend on GPL-2.0-only code, which conflicts with Apache
  withCertGenerators ? false,
}:

stdenv.mkDerivation rec {
  pname = "leancrypto";
  version = "1.9.1";

  src = fetchFromGitHub {
    owner = "smuellerDD";
    repo = "leancrypto";
    rev = "v${version}";
    hash = "sha256-7+GWgGJsclKUegFKByVIlQ+71AwRljUwQrsqA5r2iZQ=";
  };

  patches = [
    # Fix gnutls getting linked with execstack
    (fetchpatch {
      url = "https://github.com/smuellerDD/leancrypto/commit/5daff8c2cc76c5a032ac8508a34aedaaac29f59e.diff";
      hash = "sha256-UDrfibrnN/PpYpH0a9OjF/mhoutuay2cCjWnetGWSbU=";
    })
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [
    # Fix status_tester_json.sh removing TMPDIR on exit
    (fetchpatch {
      url = "https://github.com/smuellerDD/leancrypto/commit/8ebd3f57d20f420285121b39cd97ef958c9a72fa.diff";
      hash = "sha256-gsEdGpCRtscUeNSU/AkcaHpiZPczvN+9mBjbmee1qmg=";
    })
    ./fix-status_tester_json-jq.patch
  ];

  outputs = [
    "out"
    "doc"
  ];

  postPatch = ''
    patchShebangs addon/*.sh apps/tests/*.sh

  ''
  + lib.optionalString stdenv.hostPlatform.isDarwin ''
    substituteInPlace internal/tests/status_tester_json.sh --replace-fail /usr/bin/jq "${lib.getExe jq}"
    substituteInPlace apps/tests/csr_tester.sh apps/tests/siggen_tester.sh --replace-fail /usr/bin/openssl "${lib.getExe openssl}"

  ''
  + ''
    # remove GPLv2 code that shouldn't be used for userspace builds
    # https://github.com/smuellerDD/leancrypto/blob/8920e81b57504bf7504238bcb148f4abc12ae39b/LICENSE
    rm internal/api/errno_private.h internal/api/errno_private-base.h
  ''
  # make sure we don't link this GPL-2.0-only file
  + lib.optionalString (!withCertGenerators) ''
    rm asn1/src/asn1_encoder_helper.c
  '';

  mesonFlags = [
    (lib.mesonEnable "x509_generator" withCertGenerators)
    (lib.mesonEnable "x509_csr_generator" withCertGenerators)
    (lib.mesonEnable "pkcs7_generator" withCertGenerators)
    (lib.mesonEnable "pkcs8_generator" withCertGenerators)
  ];

  strictDeps = true;

  # meson needs a build platform compiler for the FIPS integrity hasher
  depsBuildBuild = lib.optionals (stdenv.buildPlatform != stdenv.hostPlatform) [
    buildPackages.stdenv.cc
  ];

  nativeBuildInputs = [
    meson
    ninja
    doxygen
  ];

  doCheck = true;

  __structuredAttrs = true;

  # Force static linking to optimize closure; see gnutls.
  postInstall = lib.optionalString stdenv.hostPlatform.hasSharedLibraries ''
    rm "$out"/lib/*${stdenv.hostPlatform.extensions.sharedLibrary}*
  '';

  meta = {
    homepage = "https://leancrypto.org/";
    description = "Lean cryptographic library usable for bare-metal environments";
    license =
      with lib.licenses;
      [
        gpl3Plus
        gpl2Plus
        bsd3
        asl20
        bsd2
        mit
        isc
        unlicense
        publicDomain
        cc0
      ]
      ++ lib.optionals withCertGenerators [
        gpl2Only
        unfree
      ];
    maintainers = with lib.maintainers; [
      solomonv
      vcunat
    ];
    platforms = lib.platforms.all;
  };
}
