{
  _class = "nixosTest";
  name = "modular-user-service";

  nodes.machine =
    { pkgs, ... }:
    let
      sleep = [
        "${pkgs.coreutils}/bin/sleep"
        "infinity"
      ];
    in
    {
      system.userServices.everyone.process.argv = sleep;

      users.users.alice = {
        isNormalUser = true;
        services.hello.process.argv = sleep;
      };

      users.users.bob.isNormalUser = true;

      system.stateVersion = "26.05";
    };

  testScript = ''
    machine.start()
    machine.wait_for_unit("multi-user.target")

    # start the user managers without interactive login
    machine.succeed("loginctl enable-linger alice bob")

    for user in ["alice", "bob"]:
        machine.wait_until_succeeds(
            f"systemctl --user --machine={user}@ is-active basic.target", timeout=30
        )

    # alice gets her `hello` unit
    machine.wait_until_succeeds(
        "systemctl --user --machine=alice@ is-active hello.service", timeout=30
    )

    # alice's unit is in `XDG_CONFIG_DIRS`, which has priority over `/etc/systemd/user`
    machine.succeed(
        "systemctl --user --machine=alice@ show -P FragmentPath hello.service"
        " | grep -qx /etc/profiles/per-user/alice/etc/xdg/systemd/user/hello.service"
    )

    # bob doesn't have alice's unit
    machine.succeed(
        "systemctl --user --machine=bob@ show -P LoadState hello.service | grep -qx not-found"
    )

    # global user services start for all users
    for user in ["alice", "bob"]:
        machine.wait_until_succeeds(
            f"systemctl --user --machine={user}@ is-active everyone.service", timeout=30
        )
  '';
}
