# Run:
#   nix-build -A nixosTests.modularUserServiceUnit

{
  evalSystem,
  runCommand,
  hello,
  ...
}:

let
  machine = evalSystem (
    { lib, ... }:
    let
      hello' = lib.getExe hello;
    in
    {
      system.userServices.greet = {
        process.argv = [
          hello'
          "--greeting"
          "hi everyone"
        ];
        configData."greeting.txt".text = "everyone";
        services.db.process.argv = [
          hello'
          "--greeting"
          "greet-db"
        ];
      };

      system.stateVersion = "26.05";
      fileSystems."/" = {
        device = "/test/dummy";
        fsType = "auto";
      };
      boot.loader.grub.enable = false;
    }
  );

  inherit (machine.config.system.build) toplevel;
in
runCommand "test-modular-user-service-systemd-units"
  {
    passthru = {
      inherit
        machine
        toplevel
        ;
    };
  }
  ''
    (
      set -x

      # global user services are in /etc/systemd/user
      grep '"hi everyone"' ${toplevel}/etc/systemd/user/greet.service
      grep '"greet-db"' ${toplevel}/etc/systemd/user/greet-db.service

      # user managers start their services and sub-services
      [[ -e ${toplevel}/etc/systemd/user/default.target.wants/greet.service ]]
      [[ -e ${toplevel}/etc/systemd/user/default.target.wants/greet-db.service ]]
      [[ ! -e ${toplevel}/etc/systemd/user/multi-user.target.wants ]]

      # `configData` is in `/etc/user-services`
      [[ $(cat ${toplevel}/etc/user-services/greet/greeting.txt) == everyone ]]
    )
    touch $out
  ''
