{
  name = "opencode";

  nodes.machine = {
    programs.opencode = {
      enable = true;
      settings = {
        model = "anthropic/claude-sonnet-4-5";
        update = "notify";
        compaction = {
          auto = true;
        };
      };
    };
  };

  nodes.noSettings = {
    programs.opencode.enable = true;
  };

  testScript = ''
    start_all()

    machine.succeed("test -x /run/current-system/sw/bin/opencode")
    machine.succeed("test -f /etc/opencode/opencode.json")
    machine.succeed("grep -F 'anthropic/claude-sonnet-4-5' /etc/opencode/opencode.json")
    machine.succeed("grep -F '\"update\"' /etc/opencode/opencode.json")
    machine.succeed("grep -F '\"notify\"' /etc/opencode/opencode.json")
    machine.succeed("grep -F '\"auto\"' /etc/opencode/opencode.json")

    noSettings.succeed("test -x /run/current-system/sw/bin/opencode")
    noSettings.succeed("test ! -e /etc/opencode/opencode.json")
  '';
}
