{
  name = "teamviewer";

  node.pkgsReadOnly = false;
  nodes.machine = {
    nixpkgs.config.allowUnfreePackages = [ "teamviewer" ];
    services.teamviewer.enable = true;
  };

  testScript = ''
    from datetime import timedelta

    timeout = timedelta(seconds=30)
    get_owner = (
        "busctl --system call org.freedesktop.DBus /org/freedesktop/DBus "
        "org.freedesktop.DBus GetNameOwner s com.teamviewer.TeamViewer.Daemon"
    )

    machine.wait_for_unit("multi-user.target")
    machine.wait_for_unit("teamviewerd.service", timeout=timeout)
    old_owner = machine.wait_until_succeeds(get_owner, timeout=timeout).strip()

    machine.succeed("systemctl restart teamviewerd.service")
    machine.wait_for_unit("teamviewerd.service", timeout=timeout)
    new_owner = machine.wait_until_succeeds(get_owner, timeout=timeout).strip()
    t.assertNotEqual(old_owner, new_owner, "teamviewerd reused its D-Bus connection after restart")
  '';
}
