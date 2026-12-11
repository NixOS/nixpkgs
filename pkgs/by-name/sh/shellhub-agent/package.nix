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
<<<<<<< HEAD
<<<<<<< HEAD
  version = "0.32.0";
=======
<<<<<<< HEAD
  version = "0.32.0";
=======
  version = "0.33.0";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  version = "0.33.0";
=======
  version = "0.32.0";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

  src = fetchFromGitHub {
    owner = "shellhub-io";
    repo = "shellhub";
    rev = "v${finalAttrs.version}";
<<<<<<< HEAD
<<<<<<< HEAD
    hash = "sha256-gGWQ1hsDtdhhYhMnNwSABcdNpmaqL2oLQ3TsdOYZeHE=";
=======
<<<<<<< HEAD
    hash = "sha256-gGWQ1hsDtdhhYhMnNwSABcdNpmaqL2oLQ3TsdOYZeHE=";
=======
    hash = "sha256-VVhtzOu3DYXJzCUeOVViJTRCUFy/YrfkzyKP4dIjnHQ=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
    hash = "sha256-VVhtzOu3DYXJzCUeOVViJTRCUFy/YrfkzyKP4dIjnHQ=";
=======
    hash = "sha256-gGWQ1hsDtdhhYhMnNwSABcdNpmaqL2oLQ3TsdOYZeHE=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
  };

  modRoot = "./agent";

<<<<<<< HEAD
<<<<<<< HEAD
  vendorHash = "sha256-yHN+o5W5ka5Wi1u33uht1r4y140QH7Bn/z2+Uc4G90Q=";
=======
<<<<<<< HEAD
  vendorHash = "sha256-yHN+o5W5ka5Wi1u33uht1r4y140QH7Bn/z2+Uc4G90Q=";
=======
  vendorHash = "sha256-duQLOEaBSQRMlC373MDhriBPsGyoxY8mlkG8qXe2oh0=";
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
  vendorHash = "sha256-duQLOEaBSQRMlC373MDhriBPsGyoxY8mlkG8qXe2oh0=";
=======
  vendorHash = "sha256-yHN+o5W5ka5Wi1u33uht1r4y140QH7Bn/z2+Uc4G90Q=";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)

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
<<<<<<< HEAD
<<<<<<< HEAD
      --replace-fail 'do sleep ' 'do ${coreutils}/bin/sleep '
=======
<<<<<<< HEAD
      --replace-fail 'do sleep ' 'do ${coreutils}/bin/sleep '
=======
      --replace-fail 'do sleep ' 'do ${coreutils}/bin/sleep ' \
      --replace-fail '"sleep 60 & ' '"${coreutils}/bin/sleep 60 & ' \
      --replace-fail '&& mv %[1]s' '&& ${coreutils}/bin/mv %[1]s'
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
      --replace-fail 'do sleep ' 'do ${coreutils}/bin/sleep ' \
      --replace-fail '"sleep 60 & ' '"${coreutils}/bin/sleep 60 & ' \
      --replace-fail '&& mv %[1]s' '&& ${coreutils}/bin/mv %[1]s'
=======
      --replace-fail 'do sleep ' 'do ${coreutils}/bin/sleep '
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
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
