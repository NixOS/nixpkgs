{
  name = "limnoria";

  containers.machine = {
    services.limnoria = {
      enable = true;
      extraArgs = {
        debug = true;
      };
      initialConfigFile = builtins.toFile "limnoria.cfg" ''
        supybot.directories.backup: /var/lib/limnoria/backup
        supybot.directories.conf: /var/lib/limnoria/conf
        supybot.directories.data: /var/lib/limnoria/data
        supybot.directories.data.tmp: /var/lib/limnoria/tmp
        supybot.directories.data.web: /var/lib/limnoria/web
        supybot.directories.log: /var/lib/limnoria/logs
        supybot.networks: localhost
        supybot.networks.localhost.servers: 127.0.0.1:6667
        supybot.networks.localhost.ssl: False
        supybot.networks.localhost.channels: #test
        supybot.nick: testbot
        supybot.user: Limnoria test bot
      '';
    };
    services.solanum = {
      enable = true;
    };
  };

  testScript = ''
    machine.wait_for_unit("limnoria.service")
    machine.wait_until_succeeds(
        "journalctl -eu limnoria.service | grep 'Join to #test on localhost synced'"
    )

    machine.log(machine.succeed("systemd-analyze security limnoria.service | grep -v ✓"))
  '';
}
