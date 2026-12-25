{
  lib,
  stdenv,
  aws-lc,
  capnproto,
  fetchFromGitHub,
  installShellFiles,
  libghostty-vt,
  llvmPackages,
  nix-update-script,
  pkg-config,
  protobuf,
  rustPlatform,
  zstd,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "turbo-unwrapped";
  version = "2.11.18";

  src = fetchFromGitHub {
    owner = "vercel";
    repo = "turborepo";
    tag = "v${finalAttrs.version}";
    hash = "sha256-x61/XYgwnVcO37+UdBaTgo1D/WnjKvnP0wiTUzmzPBY=";
  };

  patches = [
    # Fix build against Rust >= 1.100
    # https://github.com/vercel/turborepo/pull/14365
    ./rename-box-deref.patch
  ];

  cargoHash = "sha256-N/ldaaGuovw1rFFBS5+laWv01N7YyAufeSBurhIEj30=";

  nativeBuildInputs = [
    capnproto
    installShellFiles
    pkg-config
    protobuf
  ]
  # https://github.com/vercel/turbo/blob/ea740706e0592b3906ab34c7cfa1768daafc2a84/CONTRIBUTING.md#linux-dependencies
  ++ lib.optionals stdenv.hostPlatform.isLinux [ llvmPackages.bintools ];

  buildInputs = [
    aws-lc
    libghostty-vt
    zstd
  ];

  env = {
    # nightly features are used
    RUSTC_BOOTSTRAP = 1;
  };

  cargoBuildFlags = [
    "--package"
    "turbo"
  ];

  # Browser tests time out with chromium and google-chrome
  doCheck = false;

  postInstall = lib.optionalString (stdenv.buildPlatform.canExecute stdenv.hostPlatform) ''
    installShellCompletion --cmd turbo \
      --bash <($out/bin/turbo completion bash) \
      --fish <($out/bin/turbo completion fish) \
      --zsh <($out/bin/turbo completion zsh)
  '';

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "High-performance build system for JavaScript and TypeScript codebases";
    homepage = "https://turbo.build/";
    changelog = "https://github.com/vercel/turborepo/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [
      getchoo
      hythera
    ];
    mainProgram = "turbo";
  };
})
