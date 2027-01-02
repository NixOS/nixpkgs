{
  lib,
  aws-lc,
  rustPlatform,
  fetchFromGitHub,
  installShellFiles,
  pkg-config,
  nixosTests,
  stdenv,
  cacert,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "dufs";
  version = "0.49.0";

  src = fetchFromGitHub {
    owner = "sigoden";
    repo = "dufs";
    rev = "v${finalAttrs.version}";
    hash = "sha256-zpV6gqMoaJp5+1du24NFCS4OLO5aAHeBuvk3L7P+9Fw=";
  };

  cargoHash = "sha256-uFBke7zGG7c0Pk/MbJa4VkEhxWgJquPFPXrnIj/bN9I=";

  nativeBuildInputs = [ installShellFiles ];

  nativeCheckInputs = [ pkg-config ];
  checkInputs = [ aws-lc ];

  __darwinAllowLocalNetworking = true;

  # The tests pick free ports in a racy way when run in parallel.
  dontUseCargoParallelTests = true;

  preCheck = ''
    export SSL_CERT_FILE=${cacert}/etc/ssl/certs/ca-bundle.crt
  '';

  checkFlags = [
    # tests depend on network interface, may fail with virtual IPs.
    "--skip=validate_printed_urls"
  ];

  postInstall = lib.optionalString (stdenv.buildPlatform.canExecute stdenv.hostPlatform) ''
    installShellCompletion --cmd dufs \
      --bash <($out/bin/dufs --completions bash) \
      --fish <($out/bin/dufs --completions fish) \
      --zsh <($out/bin/dufs --completions zsh)
  '';

  passthru.tests = { inherit (nixosTests) dufs; };

  meta = {
    description = "File server that supports static serving, uploading, searching, accessing control, webdav";
    mainProgram = "dufs";
    homepage = "https://github.com/sigoden/dufs";
    changelog = "https://github.com/sigoden/dufs/blob/${finalAttrs.src.rev}/CHANGELOG.md";
    license =
      with lib.licenses;
      OR [
        asl20
        mit
      ];
    maintainers = with lib.maintainers; [
      font44
      holymonson
    ];
  };
})
