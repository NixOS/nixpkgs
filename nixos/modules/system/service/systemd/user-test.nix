# Run:
#   nix-build -A nixosTests.modularUserServiceUnit

{
  lib,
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

      users.users.alice = {
        isNormalUser = true;
        services.hello = {
          process.argv = [
            hello'
            "--greeting"
            "hi alice"
          ];
          configData."greeting.txt".text = "alice";
        };
        services.bar = {
          process.argv = [
            hello'
            "--greeting"
            "bar"
          ];
          services.db.process.argv = [
            hello'
            "--greeting"
            "bar-db"
          ];
        };
      };

      users.users.bob = {
        isNormalUser = true;
        # bob's hello unit is not alice's
        services.hello.process.argv = [
          hello'
          "--greeting"
          "hi bob"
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

  # A per-user service with a unit name that `system.userServices` also uses
  clashing = evalSystem {
    system.userServices.greet.process.argv = [ "/bin/true" ];
    users.users.alice = {
      isNormalUser = true;
      services.greet.process.argv = [ "/bin/true" ];
      # no clash: the sub-service is `alice-db`, not `greet-db`
      services.alice.services.db.process.argv = [ "/bin/true" ];
    };
    system.stateVersion = "26.05";
    fileSystems."/" = {
      device = "/test/dummy";
      fsType = "auto";
    };
    boot.loader.grub.enable = false;
  };
  clashMessages = map (a: a.message) (lib.filter (a: !a.assertion) clashing.config.assertions);

  inherit (machine.config.system.build) toplevel;

  aliceProfile = machine.config.environment.etc."profiles/per-user/alice".source;
  bobProfile = machine.config.environment.etc."profiles/per-user/bob".source;
  aliceHelloPath = machine.config.users.users.alice.services.hello.configData."greeting.txt".path;
in
assert lib.assertMsg (
  lib.length clashMessages == 1
  && lib.hasInfix "users.users.alice.services" (lib.head clashMessages)
  && lib.hasInfix "`greet.service`" (lib.head clashMessages)
  && !lib.hasInfix "alice-db" (lib.head clashMessages)
) "unexpected assertions for unit name clashes: ${builtins.toJSON clashMessages}";
runCommand "test-modular-user-service-systemd-units"
  {
    passthru = {
      inherit
        machine
        toplevel
        aliceProfile
        bobProfile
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

      # per-user services are not in `/etc/systemd/user`, where all users can see them
      for unit in hello bar bar-db; do
        [[ ! -e ${toplevel}/etc/systemd/user/$unit.service ]]
      done
      [[ -z $(grep -r -l -e 'hi alice' -e 'hi bob' ${toplevel}/etc/systemd/user/) ]]

      # alice's profile has her units, with local names, in `etc/xdg`, which the
      # user manager searches before `/etc/systemd/user`
      grep '"hi alice"' ${aliceProfile}/etc/xdg/systemd/user/hello.service
      grep '"bar"' ${aliceProfile}/etc/xdg/systemd/user/bar.service
      grep '"bar-db"' ${aliceProfile}/etc/xdg/systemd/user/bar-db.service

      # the user manager starts its units
      [[ -e ${aliceProfile}/etc/xdg/systemd/user/default.target.wants/hello.service ]]
      [[ -e ${aliceProfile}/etc/xdg/systemd/user/default.target.wants/bar.service ]]
      [[ -e ${aliceProfile}/etc/xdg/systemd/user/default.target.wants/bar-db.service ]]
      [[ ! -e ${aliceProfile}/etc/xdg/systemd/user/multi-user.target.wants ]]

      # alice's `configData` is in her profile
      [[ ${aliceHelloPath} == /etc/profiles/per-user/alice/etc/xdg/user-services/hello/greeting.txt ]]
      [[ $(cat ${aliceProfile}/etc/xdg/user-services/hello/greeting.txt) == alice ]]

      # bob's profile only has his units
      grep '"hi bob"' ${bobProfile}/etc/xdg/systemd/user/hello.service
      [[ -z $(grep '"hi alice"' ${bobProfile}/etc/xdg/systemd/user/hello.service) ]]
      [[ ! -e ${bobProfile}/etc/xdg/systemd/user/bar.service ]]
      [[ ! -e ${bobProfile}/etc/xdg/user-services/hello/greeting.txt ]]
    )
    touch $out
  ''
