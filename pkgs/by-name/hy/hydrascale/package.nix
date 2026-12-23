{
  lib,
  buildGoModule,
  fetchFromGitHub,
  installShellFiles,
  makeWrapper,
  coreutils,
  iproute2,
  iptables,
  procps,
  tailscale,
  versionCheckHook,
  nix-update-script,
  nixosTests,
  stdenv,
}:

buildGoModule (finalAttrs: {
  pname = "hydrascale";
  version = "1.8.2";

  __structuredAttrs = true;
  strictDeps = true;

  src = fetchFromGitHub {
    owner = "Crank-Git";
    repo = "Hydrascale";
    tag = "v${finalAttrs.version}";
    hash = "sha256-t+8Z/QkcG33GQxA/tpGjkMB3I4RsnIsIRPjgmdwnUcQ=";
  };

  vendorHash = "sha256-eQHU0tkhWIAqVMp9mAsD8Se53QOGdUA9rbk4QdpvpnQ=";

  env.CGO_ENABLED = "0";

  subPackages = [ "cmd/hydrascale" ];

  ldflags = [
    "-s"
    "-w"
    "-X main.version=${finalAttrs.version}"
  ];

  nativeBuildInputs = [
    installShellFiles
    makeWrapper
  ];

  # the daemon shells out to ip, ss, iptables, sysctl, tailscale and tailscaled; suffix so
  # the system's own tailscale wins when there is one
  postInstall = ''
    wrapProgram $out/bin/hydrascale \
      --suffix PATH : ${
        lib.makeBinPath [
          iproute2
          iptables
          procps
          tailscale
        ]
      }

    # the unit file that `hydrascale install` writes to /etc/systemd/system
    install -Dm644 cmd/hydrascale/hydrascale.service -t $out/lib/systemd/system
    substituteInPlace $out/lib/systemd/system/hydrascale.service \
      --replace-fail /usr/local/bin/hydrascale $out/bin/hydrascale \
      --replace-fail /bin/kill ${lib.getExe' coreutils "kill"}
  ''
  + lib.optionalString (stdenv.buildPlatform.canExecute stdenv.hostPlatform) ''
    installShellCompletion --cmd hydrascale \
      --bash <($out/bin/hydrascale completion bash) \
      --fish <($out/bin/hydrascale completion fish) \
      --zsh <($out/bin/hydrascale completion zsh)
  '';

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;

  passthru = {
    tests = { inherit (nixosTests) hydrascale; };
    updateScript = nix-update-script { };
  };

  meta = {
    description = "Run multiple Tailscale tailnets simultaneously on one Linux host";
    longDescription = ''
      Hydrascale runs one tailscaled per tailnet, each inside its own network
      namespace, and reconciles the host toward a declarative YAML config. It
      handles host routes, per-tailnet MagicDNS, local reachability rules and
      Headscale control servers.
    '';
    homepage = "https://github.com/Crank-Git/Hydrascale";
    changelog = "https://github.com/Crank-Git/Hydrascale/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ sophronesis ];
    platforms = lib.platforms.linux;
    mainProgram = "hydrascale";
  };
})
