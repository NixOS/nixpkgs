{
  lib,
  stdenv,
  buildGoModule,
  fetchFromGitHub,
  makeWrapper,
  pkg-config,
  iptables,
  iw,
  libpcap,
  libnfnetlink,
  libnetfilter_queue,
  libusb1,
}:

buildGoModule (finalAttrs: {
  pname = "bettercap";
  version = "2.43.0";

  src = fetchFromGitHub {
    owner = "bettercap";
    repo = "bettercap";
    rev = "v${finalAttrs.version}";
    sha256 = "sha256-MXqenfyPHYdPMVoIECoHtSB3sSImfMNYoAI0e+qn7DU=";
  };

  vendorHash = "sha256-fQsg075SFS7ybYkRIvKq1SBFW90d/7io+avddNiMfkE=";

  nativeBuildInputs = [
    makeWrapper
    pkg-config
  ];
  buildInputs = [
    libpcap
    libusb1
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [
    libnfnetlink
    libnetfilter_queue
  ];

  # Wrap run-time dependencies
  postFixup = lib.optionalString stdenv.hostPlatform.isLinux ''
    wrapProgram $out/bin/bettercap \
      --prefix PATH : ${
        lib.makeBinPath [
          iptables
          iw
        ]
      }
  '';

  __darwinAllowLocalNetworking = true;

  meta = {
    description = "Man in the middle tool";
    longDescription = ''
      BetterCAP is a powerful, flexible and portable tool created to perform various
      types of MITM attacks against a network, manipulate HTTP, HTTPS and TCP traffic
      in realtime, sniff for credentials and much more.
    '';
    homepage = "https://www.bettercap.org/";
    license = lib.licenses.gpl3Only;
    mainProgram = "bettercap";
  };
})
