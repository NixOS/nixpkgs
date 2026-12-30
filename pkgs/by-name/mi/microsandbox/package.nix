{
  lib,
  callPackage,
  fetchFromGitHub,
  rustPlatform,
  pkgsStatic,
  pkg-config,
  makeWrapper,
  aws-lc,
  sqlite,
  zstd,
  versionCheckHook,
  nix-update-script,
}:

let
  version = "0.8.7";

  src = fetchFromGitHub {
    owner = "superradcompany";
    repo = "microsandbox";
    tag = "v${version}";
    hash = "sha256-5KtgvQYHy8EJV2J4J+9KjgxzmlqCxPL5O35y0C2cDKs=";
  };

  cargoHash = "sha256-V6wzCJkErcXsG/w9E2KV3/8sA8YeeOYAWEVft52QA9A=";

  libkrunfw-msb = callPackage ./libkrunfw.nix { };

  # The guest agent (`agentd`) is injected into Linux microVM guests and must be
  # a statically linked musl ELF binary matching the target architecture.
  agentd = pkgsStatic.rustPlatform.buildRustPackage {
    pname = "microsandbox-agentd";
    inherit version src cargoHash;
    __structuredAttrs = true;

    cargoBuildFlags = [
      "-p"
      "microsandbox-agentd"
    ];

    nativeBuildInputs = [
      pkgsStatic.buildPackages.pkg-config
    ];

    # Guest agent tests require a running microVM / KVM environment.
    doCheck = false;
  };
in
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "microsandbox";
  inherit version src cargoHash;
  __structuredAttrs = true;

  nativeBuildInputs = [
    pkg-config
    makeWrapper
  ];

  buildInputs = [
    aws-lc
    sqlite
    zstd
  ];

  env = {
    MSB_EMBED_AGENTD_PATH = "${agentd}/bin/agentd";
  };

  cargoBuildFlags = [
    "-p"
    "microsandbox-cli"
  ];

  # Keep `download-binaries` disabled for sandbox purity, while enabling
  # `embed-binaries` so `agentd` is embedded at build time along with its
  # compile-time capability markers.
  buildNoDefaultFeatures = true;
  buildFeatures = [
    "net"
    "embed-binaries"
    "keyring"
    "ssh"
  ];

  # Integration tests require KVM (/dev/kvm) and network access.
  doCheck = false;

  postInstall = ''
    wrapProgram $out/bin/msb \
      --set-default MSB_LIBKRUNFW_PATH "${libkrunfw-msb}/lib/libkrunfw.so.5"
  '';

  nativeInstallCheckInputs = [
    versionCheckHook
  ];
  doInstallCheck = true;

  passthru = {
    inherit agentd libkrunfw-msb;
    updateScript = nix-update-script { };
  };

  meta = {
    description = "Self-hosted microVM sandboxes powered by libkrun";
    homepage = "https://github.com/superradcompany/microsandbox";
    changelog = "https://github.com/superradcompany/microsandbox/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.asl20;
    maintainers = [ ];
    platforms = [
      "x86_64-linux"
      "aarch64-linux"
    ];
    mainProgram = "msb";
  };
})
