{ pkgs, makeInstalledTest, ... }:

makeInstalledTest {
  tested = pkgs.ibus;

  testConfig = { config, ... }: {
    i18n.supportedLocales = [ "all" ];
    i18n.inputMethod = {
      enable = true;
      type = "ibus";
    };
    services.xserver.xkb.extraLayouts.test-layout = {
      description = "IBus test layout";
      languages = [
        "eng"
        "fra"
      ];
      symbolsFile = pkgs.writeText "test-layout" ''
        xkb_symbols "basic" { include "us(basic)" };
      '';
    };
    systemd.user.services.ibus-daemon = {
      serviceConfig.ExecStart = "${config.i18n.inputMethod.package}/bin/ibus-daemon --xim --verbose";
      wantedBy = [ "graphical-session.target" ];
      partOf = [ "graphical-session.target" ];
    };
  };

  preTestScript = ''
    with subtest("IBus registers custom and stock XKB engines"):
        engines = machine.wait_until_succeeds("ibus list-engine --name-only").splitlines()
        assert "xkb:test-layout::eng" in engines
        assert "xkb:test-layout::fra" in engines
        assert "xkb:us::eng" in engines
  '';

  withX11 = true;
}
