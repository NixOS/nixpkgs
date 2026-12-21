{
  lib,
  buildGoModule,
  fetchFromGitHub,
  versionCheckHook,
}:

buildGoModule (finalAttrs: {
  pname = "do-agent";
  version = "3.18.18";

  src = fetchFromGitHub {
    owner = "digitalocean";
    repo = "do-agent";
    tag = finalAttrs.version;
    sha256 = "sha256-UsEktFMoGN2Draf6/tG6fCyGY1adzyK3eos4607FE0o=";
  };

  ldflags = [
    "-X main.version=${finalAttrs.version}"
  ];

  vendorHash = null;

  doCheck = false;

  postInstall = ''
    install -Dm444 -t $out/lib/systemd/system $src/packaging/etc/systemd/system/do-agent.service
  '';

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;

  meta = {
    description = "DigitalOcean droplet system metrics agent";
    mainProgram = "do-agent";
    longDescription = ''
      do-agent is a program provided by DigitalOcean that collects system
      metrics from a DigitalOcean Droplet (on which the program runs) and sends
      them to DigitalOcean to provide resource usage graphs and alerting.
    '';
    homepage = "https://github.com/digitalocean/do-agent";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ kamadorueda ];
    platforms = lib.platforms.linux;
  };
})
