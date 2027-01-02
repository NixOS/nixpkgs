{
  lib,
  buildGoModule,
  coreutils,
  fetchFromGitHub,
  nix-update-script,
  makeWrapper,
  openssh,
  libxcrypt,
  testers,
  shellhub-agent,
}:

buildGoModule (finalAttrs: {
  pname = "shellhub-agent";
  version = "0.33.0";

  src = fetchFromGitHub {
    owner = "shellhub-io";
    repo = "shellhub";
    rev = "v${finalAttrs.version}";
    hash = "sha256-VVhtzOu3DYXJzCUeOVViJTRCUFy/YrfkzyKP4dIjnHQ=";
  };

  modRoot = "./agent";

  vendorHash = "sha256-duQLOEaBSQRMlC373MDhriBPsGyoxY8mlkG8qXe2oh0=";

  ldflags = [
    "-s"
    "-w"
    "-X main.AgentVersion=v${finalAttrs.version}"
  ];

  preCheck = ''
    substituteInPlace server/modes/host/sessioner_native_test.go \
      --replace-fail '"/bin/true"' '"${coreutils}/bin/true"' \
      --replace-fail 'touch %s' '${coreutils}/bin/touch %s' \
      --replace-fail '$(seq ' '$(${coreutils}/bin/seq ' \
      --replace-fail 'do sleep ' 'do ${coreutils}/bin/sleep ' \
      --replace-fail '"sleep 60 & ' '"${coreutils}/bin/sleep 60 & ' \
      --replace-fail '&& mv %[1]s' '&& ${coreutils}/bin/mv %[1]s'
  '';

  passthru = {
    updateScript = nix-update-script { };

    tests.version = testers.testVersion {
      package = shellhub-agent;
      command = "agent --version";
      version = "v${finalAttrs.version}";
    };
  };

  nativeBuildInputs = [ makeWrapper ];
  buildInputs = [ libxcrypt ];

  postInstall = ''
    wrapProgram $out/bin/agent --prefix PATH : ${lib.makeBinPath [ openssh ]}
  '';

  meta = {
    description = "Enables easy access any Linux device behind firewall and NAT";
    longDescription = ''
      ShellHub is a modern SSH server for remotely accessing Linux devices via
      command line (using any SSH client) or web-based user interface, designed
      as an alternative to _sshd_. Think ShellHub as centralized SSH for the the
      edge and cloud computing.
    '';
    homepage = "https://shellhub.io/";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ otavio ];
    platforms = lib.platforms.linux;
    mainProgram = "agent";
  };
})
