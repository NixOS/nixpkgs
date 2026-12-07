{
  _class = "nixosTest";
  name = "modular-user-service";

  nodes.machine =
    { pkgs, ... }:
    {
      system.userServices.everyone.process.argv = [
        "${pkgs.coreutils}/bin/sleep"
        "infinity"
      ];

      users.users.alice.isNormalUser = true;
      users.users.bob.isNormalUser = true;

      system.stateVersion = "26.05";
    };

  testScript = ''
    machine.start()
    machine.wait_for_unit("multi-user.target")

    # start the user managers without interactive login
    machine.succeed("loginctl enable-linger alice bob")

    # Global user services start for all users.
    for user in ["alice", "bob"]:
        machine.wait_until_succeeds(
            f"systemctl --user --machine={user}@ is-active everyone.service", timeout=30
        )
  '';
}
