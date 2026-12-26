{
  lib,
  buildGo127Module,
  fetchFromGitHub,
  installShellFiles,
  iana-etc,
  libredirect,
  nix-update-script,
  nixosTests,
  postgresql,
  stdenv,
}:
buildGo127Module (finalAttrs: {
  pname = "headscale";
  version = "0.29.9";

  src = fetchFromGitHub {
    owner = "juanfont";
    repo = "headscale";
    tag = "v${finalAttrs.version}";
    hash = "sha256-wvGWYKJl2pEfDYxq5nyNbRUgGOGQyx2JAZ68XGcDOu8=";
  };

  postPatch = ''
    substituteInPlace go.mod \
      --replace-fail "1.27.5" "1.27.4"

    substituteInPlace hscontrol/types/version.go \
      --replace-fail 'Version:   "dev"' 'Version: "${finalAttrs.version}"' \
      --replace-fail 'Commit:    "unknown"' 'Commit: "${finalAttrs.src.tag}"'
  '';

  vendorHash = "sha256-MNDouH+24jQnAyM9jpkGsCDFQS8FX84um+dEjeUgjx8=";

  subPackages = [ "cmd/headscale" ];

  nativeBuildInputs = [ installShellFiles ];

  nativeCheckInputs = [
    libredirect.hook
    postgresql
  ];

  checkFlags = [ "-short" ];

  preCheck = lib.optionalString stdenv.hostPlatform.isDarwin ''
    export NIX_REDIRECTS=/etc/protocols=${iana-etc}/etc/protocols:/etc/services=${iana-etc}/etc/services
  '';

  postInstall = lib.optionalString (stdenv.buildPlatform.canExecute stdenv.hostPlatform) ''
    installShellCompletion --cmd headscale \
      --bash <($out/bin/headscale completion bash) \
      --fish <($out/bin/headscale completion fish) \
      --zsh <($out/bin/headscale completion zsh)
  '';

  passthru = {
    tests = { inherit (nixosTests) headscale; };

    updateScript = nix-update-script { extraArgs = [ "--version-regex=^v([0-9.]+)$" ]; };
  };

  meta = {
    homepage = "https://github.com/juanfont/headscale";
    changelog = "https://github.com/juanfont/headscale/releases/tag/v${finalAttrs.version}";
    description = "Open source, self-hosted implementation of the Tailscale control server";
    longDescription = ''
      Tailscale is a modern VPN built on top of Wireguard. It works like an
      overlay network between the computers of your networks - using all kinds
      of NAT traversal sorcery.

      Everything in Tailscale is Open Source, except the GUI clients for
      proprietary OS (Windows and macOS/iOS), and the
      'coordination/control server'.

      The control server works as an exchange point of Wireguard public keys for
      the nodes in the Tailscale network. It also assigns the IP addresses of
      the clients, creates the boundaries between each user, enables sharing
      machines between users, and exposes the advertised routes of your nodes.

      Headscale implements this coordination server.
    '';
    license = lib.licenses.bsd3;
    mainProgram = "headscale";
    maintainers = with lib.maintainers; [
      kradalby
      misterio77
      debtquity
    ];
  };
})
