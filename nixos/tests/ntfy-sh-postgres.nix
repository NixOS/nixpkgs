{ pkgs, lib, ... }:
{
  name = "ntfy-sh-postgres";
  meta.maintainers = with lib.maintainers; [ weriomat ];

  nodes.machine = _: {
    services.ntfy-sh.enable = true;
    services.ntfy-sh.settings.base-url = "http://localhost:2586";
    services.ntfy-sh.database.type = "postgresql";
    services.ntfy-sh.settings.auth-default-access = "deny-all";

    # By default we write statistics at a 1 minute interval to the DB, this is the lowest this value can go
    services.ntfy-sh.settings.manager-interval = "5s";

    # Create a user with user:123
    services.ntfy-sh.environmentFile = pkgs.writeText "ntfy.env" ''
      NTFY_AUTH_USERS='user:$2a$12$W2v7IQhkayvJOYRpg6YEruxj.jUO3R2xQOU7s1vC3HzLLB9gSKJ9.:user'
      NTFY_AUTH_ACCESS='user:test:rw'
    '';
  };

  testScript = ''
    import json, time

    msg = "Test notification"

    machine.wait_for_unit("multi-user.target")

    machine.wait_for_open_port(2586)

    machine.succeed(f"curl -u user:1234 -d '{msg}' localhost:2586/test")

    # If we have a user, receive a message
    notif = json.loads(machine.succeed("curl -u user:1234 -s localhost:2586/test/json?poll=1"))
    assert msg == notif["message"], "Wrong message"

    # If we have no user, we should get forbidden, making sure the default access config works
    notif = json.loads(machine.succeed("curl -s localhost:2586/test/json?poll=1"))
    assert 403 == notif["http"], f"Should return 403, got {notif["http"]}"

    # Ntfy takes some time to to increment the counter and write it back to the db
    time.sleep(10)

    machine.succeed("sudo -u ntfy-sh psql -tAc 'select value from message_stats where value = 1;'")

    # We should have logged 1 message
    machine.succeed("sudo -u ntfy-sh psql -tAc \"select value from message_stats where key='messages'\" | grep -qx 1")

    # The user using the cli has to be able to connect to PostgreSQL
    machine.succeed("sudo -u ntfy-sh ntfy user list")
  '';
}
