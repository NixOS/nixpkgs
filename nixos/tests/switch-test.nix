# Test configuration switching. Split into parts because every
# specialisation is a full NixOS evaluation held in memory at once.
{
  lib,
  pkgs,
  part,
  ...
}:

let
  parts = [
    "basics"
    "services"
    "units"
    "user"
  ];
  forPart =
    name:
    assert lib.assertOneOf "switch-test part" part parts;
    lib.optionalAttrs (part == name);
  scriptForPart = name: lib.optionalString (part == name);

  # Simple service that can either be socket-activated or that will
  # listen on port 1234 if not socket-activated.
  # A connection to the socket causes 'hello' to be written to the client.
  socketTest =
    pkgs.writeScript "socket-test.py" # python
      ''
        #!${pkgs.python3}/bin/python3

        from socketserver import TCPServer, StreamRequestHandler
        import socket
        import os


        class Handler(StreamRequestHandler):
            def handle(self):
                self.wfile.write("hello".encode("utf-8"))


        class Server(TCPServer):
            def __init__(self, server_address, handler_cls):
                listenFds = os.getenv('LISTEN_FDS')
                if listenFds is None or int(listenFds) < 1:
                    print(f'Binding to {server_address}')
                    TCPServer.__init__(
                            self, server_address, handler_cls, bind_and_activate=True)
                else:
                    TCPServer.__init__(
                            self, server_address, handler_cls, bind_and_activate=False)
                    # Override socket
                    print(f'Got activated by {os.getenv("LISTEN_FDNAMES")} '
                          f'with {listenFds} FDs')
                    self.socket = socket.fromfd(3, self.address_family,
                                                self.socket_type)


        if __name__ == "__main__":
            server = Server(("localhost", 1234), Handler)
            server.serve_forever()
      '';

  # Per-connection (Accept=yes) socket-activated service that requires the
  # connection socket to be passed via socket activation and fails when started
  # without one. It greets the client and stays alive for as long as the
  # connection is held open.
  acceptSocketTest = pkgs.writeShellScript "accept-socket-test.sh" ''
    if [ "''${LISTEN_FDS:-0}" -lt 1 ]; then
      echo "Expected exactly one socket, got 0" >&2
      exit 4
    fi
    printf hello >&3
    exec ${lib.getExe' pkgs.coreutils "cat"} <&3 >/dev/null
  '';

  symlinkedUserUnitPackage =
    version:
    pkgs.writeTextFile {
      name = "symlinked-user-unit-${version}";
      destination = "/lib/systemd/user/symlinked.service";
      text = ''
        [Service]
        Type=oneshot
        RemainAfterExit=true
        ExecStart=${pkgs.runtimeShell} -c 'echo ${version} > %t/symlinked-version'
      '';
    };

in
{
  name = "switch-test-${part}";
  meta = with pkgs.lib.maintainers; {
    maintainers = [
      gleber
      das_j
    ];
  };

  nodes = {
    machine =
      { pkgs, lib, ... }:
      {
        environment.systemPackages = [ pkgs.socat ]; # for the socket activation stuff
        users.mutableUsers = false;

        # A lingering user so the user systemd instance is running and
        # switch-to-configuration can exercise the user-unit path.
        users.users.usertest = {
          isNormalUser = true;
          uid = 1001;
          linger = true;
        };

        # Test that no boot loader still switches, e.g. in the ISO
        boot.loader.grub.enable = false;

        specialisation =
          forPart "basics" rec {
            brokenInitInterface.configuration.config.system.systemBuilderCommands = ''
              echo "systemd 0" > $out/init-interface-version
            '';

            modifiedSystemConf.configuration.systemd.settings.Manager = {
              DefaultEnvironment = "XXX_SYSTEM=foo";
            };

            addedMount.configuration.virtualisation.fileSystems."/test" = {
              device = "tmpfs";
              fsType = "tmpfs";
            };

            addedMountOptsModified.configuration = {
              imports = [ addedMount.configuration ];
              virtualisation.fileSystems."/test".options = [ "x-test" ];
            };

            addedMountDevModified.configuration = {
              imports = [ addedMountOptsModified.configuration ];
              virtualisation.fileSystems."/test".device = lib.mkForce "ramfs";
            };

            storeMountModified.configuration = {
              virtualisation.fileSystems."/".device = lib.mkForce "auto";
            };

            automount.configuration = {
              virtualisation.fileSystems."/testauto" = {
                device = "tmpfs";
                fsType = "tmpfs";
                options = [ "x-systemd.automount" ];
              };
            };

            swap.configuration.swapDevices = lib.mkVMOverride [
              {
                device = "/swapfile";
                size = 1;
              }
            ];

          }
          // forPart "services" rec {
            simpleService.configuration = {
              systemd.services.test = {
                wantedBy = [ "multi-user.target" ];
                serviceConfig = {
                  Type = "oneshot";
                  RemainAfterExit = true;
                  ExecStart = "${pkgs.coreutils}/bin/true";
                  ExecReload = "${pkgs.coreutils}/bin/true";
                };
              };
            };

            simpleServiceSeparateActivationScript.configuration = {
              system.activatable = false;
              systemd.services.test = {
                wantedBy = [ "multi-user.target" ];
                serviceConfig = {
                  Type = "oneshot";
                  RemainAfterExit = true;
                  ExecStart = "${pkgs.coreutils}/bin/true";
                  ExecReload = "${pkgs.coreutils}/bin/true";
                };
              };
            };

            simpleServiceDifferentDescription.configuration = {
              imports = [ simpleService.configuration ];
              systemd.services.test.description = "Test unit";
            };

            simpleServiceModified.configuration = {
              imports = [ simpleService.configuration ];
              systemd.services.test.serviceConfig.X-Test = true;
            };

            simpleServiceNostop.configuration = {
              imports = [ simpleService.configuration ];
              systemd.services.test.stopIfChanged = false;
            };

            simpleServiceReload.configuration = {
              imports = [ simpleService.configuration ];
              systemd.services.test = {
                reloadIfChanged = true;
                serviceConfig.ExecReload = "${pkgs.coreutils}/bin/true";
              };
            };

            simpleServiceNorestart.configuration = {
              imports = [ simpleService.configuration ];
              systemd.services.test.restartIfChanged = false;
            };

            simpleServiceFailing.configuration = {
              imports = [ simpleServiceModified.configuration ];
              systemd.services.test.serviceConfig.ExecStart = lib.mkForce "${pkgs.coreutils}/bin/false";
            };

            autorestartService.configuration = {
              # A service that immediately goes into restarting (but without failing)
              systemd.services.autorestart = {
                wantedBy = [ "multi-user.target" ];
                serviceConfig = {
                  Type = "simple";
                  Restart = "always";
                  RestartSec = "20y"; # Should be long enough
                  ExecStart = "${pkgs.coreutils}/bin/true";
                };
              };
            };

            autorestartServiceFailing.configuration = {
              imports = [ autorestartService.configuration ];
              systemd.services.autorestart.serviceConfig = {
                ExecStart = lib.mkForce "${pkgs.coreutils}/bin/false";
              };
            };

            simpleServiceWithExtraSection.configuration = {
              imports = [ simpleServiceNostop.configuration ];
              systemd.packages = [
                (pkgs.writeTextFile {
                  name = "systemd-extra-section";
                  destination = "/etc/systemd/system/test.service";
                  text = ''
                    [X-Test]
                    X-Test-Value=a
                  '';
                })
              ];
            };

            simpleServiceWithExtraSectionOtherName.configuration = {
              imports = [ simpleServiceNostop.configuration ];
              systemd.packages = [
                (pkgs.writeTextFile {
                  name = "systemd-extra-section";
                  destination = "/etc/systemd/system/test.service";
                  text = ''
                    [X-Test2]
                    X-Test-Value=a
                  '';
                })
              ];
            };

            simpleServiceWithInstallSection.configuration = {
              imports = [ simpleServiceNostop.configuration ];
              systemd.packages = [
                (pkgs.writeTextFile {
                  name = "systemd-extra-section";
                  destination = "/etc/systemd/system/test.service";
                  text = ''
                    [Install]
                    WantedBy=multi-user.target
                  '';
                })
              ];
            };

            simpleServiceWithExtraKey.configuration = {
              imports = [ simpleServiceNostop.configuration ];
              systemd.services.test.serviceConfig."X-Test" = "test";
            };

            simpleServiceWithExtraKeyOtherValue.configuration = {
              imports = [ simpleServiceNostop.configuration ];
              systemd.services.test.serviceConfig."X-Test" = "test2";
            };

            simpleServiceWithExtraKeyOtherName.configuration = {
              imports = [ simpleServiceNostop.configuration ];
              systemd.services.test.serviceConfig."X-Test2" = "test";
            };

            simpleServiceReloadTrigger.configuration = {
              imports = [ simpleServiceNostop.configuration ];
              systemd.services.test.reloadTriggers = [ "/dev/null" ];
            };

            simpleServiceReloadTriggerModified.configuration = {
              imports = [ simpleServiceNostop.configuration ];
              systemd.services.test.reloadTriggers = [ "/dev/zero" ];
            };

            simpleServiceReloadTriggerModifiedAndSomethingElse.configuration = {
              imports = [ simpleServiceNostop.configuration ];
              systemd.services.test = {
                reloadTriggers = [ "/dev/zero" ];
                serviceConfig."X-Test" = "test";
              };
            };

            simpleServiceReloadTriggerModifiedSomethingElse.configuration = {
              imports = [ simpleServiceNostop.configuration ];
              systemd.services.test.serviceConfig."X-Test" = "test";
            };

            unitWithBackslash.configuration = {
              systemd.services."escaped\\x2ddash" = {
                wantedBy = [ "multi-user.target" ];
                serviceConfig = {
                  Type = "oneshot";
                  RemainAfterExit = true;
                  ExecStart = "${pkgs.coreutils}/bin/true";
                  ExecReload = "${pkgs.coreutils}/bin/true";
                };
              };
            };

            unitWithBackslashModified.configuration = {
              imports = [ unitWithBackslash.configuration ];
              systemd.services."escaped\\x2ddash".serviceConfig.X-Test = "test";
            };

            unitWithMultilineValue.configuration = {
              systemd.services.test.serviceConfig.ExecStart = ''
                ${pkgs.coreutils}/bin/true \
                # ignored
                ; ignored
                  blah blah
              '';
            };

            unitStartingWithDash.configuration = {
              systemd.services."-" = {
                wantedBy = [ "multi-user.target" ];
                serviceConfig = {
                  Type = "oneshot";
                  RemainAfterExit = true;
                  ExecStart = "${pkgs.coreutils}/bin/true";
                };
              };
            };

            unitStartingWithDashModified.configuration = {
              imports = [ unitStartingWithDash.configuration ];
              systemd.services."-" = {
                reloadIfChanged = true;
                serviceConfig.ExecReload = "${pkgs.coreutils}/bin/true";
              };
            };

            unitWithRequirement.configuration = {
              systemd.services.required-service = {
                wantedBy = [ "multi-user.target" ];
                serviceConfig = {
                  Type = "oneshot";
                  RemainAfterExit = true;
                  ExecStart = "${pkgs.coreutils}/bin/true";
                  ExecReload = "${pkgs.coreutils}/bin/true";
                };
              };
              systemd.services.test-service = {
                wantedBy = [ "multi-user.target" ];
                requires = [ "required-service.service" ];
                serviceConfig = {
                  Type = "oneshot";
                  RemainAfterExit = true;
                  ExecStart = "${pkgs.coreutils}/bin/true";
                  ExecReload = "${pkgs.coreutils}/bin/true";
                };
              };
            };

            unitWithRequirementModified.configuration = {
              imports = [ unitWithRequirement.configuration ];
              systemd.services.required-service.serviceConfig.X-Test = "test";
              systemd.services.test-service.reloadTriggers = [ "test" ];
            };

            unitWithRequirementModifiedNostart.configuration = {
              imports = [ unitWithRequirement.configuration ];
              systemd.services.test-service.unitConfig.RefuseManualStart = true;
            };

            unitWithTemplate.configuration = {
              systemd.services."instantiated@".serviceConfig = {
                Type = "oneshot";
                RemainAfterExit = true;
                ExecStart = "${pkgs.coreutils}/bin/true";
                ExecReload = "${pkgs.coreutils}/bin/true";
              };
              systemd.services."instantiated@one" = {
                wantedBy = [ "multi-user.target" ];
                overrideStrategy = "asDropin";
              };
              systemd.services."instantiated@two" = {
                wantedBy = [ "multi-user.target" ];
                overrideStrategy = "asDropin";
              };
            };

            unitWithTemplateModified.configuration = {
              imports = [ unitWithTemplate.configuration ];
              systemd.services."instantiated@".serviceConfig.X-Test = "test";
            };

            restart-and-reload-by-activation-script.configuration = {
              systemd.services = rec {
                simple-service = {
                  # No wantedBy so we can check if the activation script restart triggers them
                  serviceConfig = {
                    Type = "oneshot";
                    RemainAfterExit = true;
                    ExecStart = "${pkgs.coreutils}/bin/true";
                    ExecReload = "${pkgs.coreutils}/bin/true";
                  };
                };
                "templated-simple-service@" = simple-service;
                "templated-simple-service@instance".overrideStrategy = "asDropin";

                simple-restart-service = simple-service // {
                  stopIfChanged = false;
                };
                "templated-simple-restart-service@" = simple-restart-service;
                "templated-simple-restart-service@instance".overrideStrategy = "asDropin";

                simple-reload-service = simple-service // {
                  reloadIfChanged = true;
                };
                "templated-simple-reload-service@" = simple-reload-service;
                "templated-simple-reload-service@instance".overrideStrategy = "asDropin";

                no-restart-service = simple-service // {
                  restartIfChanged = false;
                };
                "templated-no-restart-service@" = no-restart-service;
                "templated-no-restart-service@instance".overrideStrategy = "asDropin";

                reload-triggers = simple-service // {
                  wantedBy = [ "multi-user.target" ];
                };
                "templated-reload-triggers@" = simple-service;
                "templated-reload-triggers@instance" = {
                  overrideStrategy = "asDropin";
                  wantedBy = [ "multi-user.target" ];
                };

                reload-triggers-and-restart-by-as = simple-service;
                "templated-reload-triggers-and-restart-by-as@" = reload-triggers-and-restart-by-as;
                "templated-reload-triggers-and-restart-by-as@instance".overrideStrategy = "asDropin";

                reload-triggers-and-restart = simple-service // {
                  stopIfChanged = false; # easier to check for this
                  wantedBy = [ "multi-user.target" ];
                };
                "templated-reload-triggers-and-restart@" = simple-service;
                "templated-reload-triggers-and-restart@instance" = {
                  overrideStrategy = "asDropin";
                  stopIfChanged = false; # easier to check for this
                  wantedBy = [ "multi-user.target" ];
                };
              };

              system.activationScripts.restart-and-reload-test = {
                supportsDryActivation = true;
                deps = [ ];
                text = ''
                  if [ "$NIXOS_ACTION" = dry-activate ]; then
                    f=/run/nixos/dry-activation-restart-list
                    g=/run/nixos/dry-activation-reload-list
                  else
                    f=/run/nixos/activation-restart-list
                    g=/run/nixos/activation-reload-list
                  fi
                  cat <<EOF >> "$f"
                  simple-service.service
                  simple-restart-service.service
                  simple-reload-service.service
                  no-restart-service.service
                  reload-triggers-and-restart-by-as.service
                  templated-simple-service@instance.service
                  templated-simple-restart-service@instance.service
                  templated-simple-reload-service@instance.service
                  templated-no-restart-service@instance.service
                  templated-reload-triggers-and-restart-by-as@instance.service
                  EOF

                  cat <<EOF >> "$g"
                  reload-triggers.service
                  reload-triggers-and-restart-by-as.service
                  reload-triggers-and-restart.service
                  templated-reload-triggers@instance.service
                  templated-reload-triggers-and-restart-by-as@instance.service
                  templated-reload-triggers-and-restart@instance.service
                  EOF
                '';
              };
            };

            restart-and-reload-by-activation-script-modified.configuration = {
              imports = [ restart-and-reload-by-activation-script.configuration ];
              systemd.services.reload-triggers-and-restart.serviceConfig.X-Modified = "test";
              systemd.services."templated-reload-triggers-and-restart@instance" = {
                overrideStrategy = "asDropin";
                serviceConfig.X-Modified = "test";
              };
            };

          }
          // forPart "units" rec {
            cycle0.configuration = {
              systemd.services.openssh = {
                wantedBy = [ "multi-user.target" ];
                path = [ pkgs.coreutils ];
                script = "while :; do echo important to be running after a switch; sleep 1; done";
              };
              systemd.services.a = {
                wantedBy = [ "multi-user.target" ];
                path = [ pkgs.coreutils ];
                script = "while :; do echo hi; sleep 1; done";
              };
              systemd.services.b = {
                wantedBy = [ "multi-user.target" ];
                path = [ pkgs.coreutils ];
                script = "while :; do echo hi; sleep 1; done";
              };
            };
            cycle.configuration = {
              systemd.services.openssh = {
                wantedBy = [ "multi-user.target" ];
                path = [ pkgs.coreutils ];
                script = "while :; do echo important to be running after a switch with change; sleep 1; done";
              };
              systemd.services.a = {
                wantedBy = [ "multi-user.target" ];
                after = [ "b.service" ];
                requires = [ "b.service" ];
                path = [ pkgs.coreutils ];
                script = "while :; do echo hi; sleep 1; done";
              };
              systemd.services.b = {
                wantedBy = [ "multi-user.target" ];
                after = [ "a.service" ];
                requires = [ "a.service" ];
                path = [ pkgs.coreutils ];
                script = "while :; do echo hi; sleep 1; done";
              };
            };

            simple-socket.configuration = {
              systemd.services.socket-activated = {
                description = "A socket-activated service";
                stopIfChanged = lib.mkDefault false;
                serviceConfig = {
                  ExecStart = socketTest;
                  ExecReload = "${pkgs.coreutils}/bin/true";
                };
              };
              systemd.sockets.socket-activated = {
                wantedBy = [ "sockets.target" ];
                listenStreams = [ "/run/test.sock" ];
                socketConfig.SocketMode = lib.mkDefault "0777";
              };
            };

            simple-socket-service-modified.configuration = {
              imports = [ simple-socket.configuration ];
              systemd.services.socket-activated.serviceConfig.X-Test = "test";
            };

            simple-socket-stop-if-changed.configuration = {
              imports = [ simple-socket.configuration ];
              systemd.services.socket-activated.stopIfChanged = true;
            };

            simple-socket-stop-if-changed-and-reloadtrigger.configuration = {
              imports = [ simple-socket.configuration ];
              systemd.services.socket-activated = {
                stopIfChanged = true;
                reloadTriggers = [ "test" ];
              };
            };

            accept-socket.configuration = {
              systemd.sockets.accept-socket = {
                wantedBy = [ "sockets.target" ];
                listenStreams = [ "/run/accept-test.sock" ];
                socketConfig = {
                  Accept = "yes";
                  SocketMode = "0777";
                };
              };
              systemd.services."accept-socket@" = {
                description = "A per-connection socket-activated service";
                serviceConfig.ExecStart = acceptSocketTest;
              };
            };

            accept-socket-service-modified.configuration = {
              imports = [ accept-socket.configuration ];
              systemd.services."accept-socket@".serviceConfig.X-Test = "test";
            };

            socket-activated-without-socket.configuration = {
              imports = [ simple-socket.configuration ];
              systemd.sockets.socket-activated.enable = false;
              systemd.services.socket-activated.wantedBy = [ "multi-user.target" ];
            };

            mount.configuration = {
              systemd.mounts = [
                {
                  description = "Testmount";
                  what = "tmpfs";
                  type = "tmpfs";
                  where = "/testmount";
                  options = "size=1M";
                  wantedBy = [ "local-fs.target" ];
                }
              ];
            };

            mountOptionsModified.configuration = {
              systemd.mounts = [
                {
                  description = "Testmount";
                  what = "tmpfs";
                  type = "tmpfs";
                  where = "/testmount";
                  options = "size=10M";
                  wantedBy = [ "local-fs.target" ];
                }
              ];
            };

            mountModified.configuration = {
              systemd.mounts = [
                {
                  description = "Testmount";
                  what = "ramfs";
                  type = "ramfs";
                  where = "/testmount";
                  options = "size=10M";
                  wantedBy = [ "local-fs.target" ];
                }
              ];
            };

            timer.configuration = {
              systemd.timers.test-timer = {
                wantedBy = [ "timers.target" ];
                timerConfig.OnCalendar = "@1395716396"; # chosen by fair dice roll
              };
              systemd.services.test-timer = {
                serviceConfig = {
                  Type = "oneshot";
                  ExecStart = "${pkgs.coreutils}/bin/true";
                };
              };
            };

            timerModified.configuration = {
              imports = [ timer.configuration ];
              systemd.timers.test-timer.timerConfig.OnCalendar = lib.mkForce "Fri 2012-11-23 16:00:00";
            };

            hybridSleepModified.configuration = {
              systemd.targets.hybrid-sleep.unitConfig.X-Test = true;
            };

            target.configuration = {
              systemd.targets.test-target.wantedBy = [ "multi-user.target" ];
              # We use this service to figure out whether the target was modified.
              # This is the only way because targets are filtered and therefore not
              # printed when they are started/stopped.
              systemd.services.test-service = {
                bindsTo = [ "test-target.target" ];
                serviceConfig.ExecStart = "${pkgs.coreutils}/bin/sleep infinity";
              };
            };

            targetModified.configuration = {
              imports = [ target.configuration ];
              systemd.targets.test-target.unitConfig.X-Test = true;
            };

            targetModifiedStopOnReconfig.configuration = {
              imports = [ target.configuration ];
              systemd.targets.test-target.unitConfig.X-StopOnReconfiguration = true;
            };

            path.configuration = {
              systemd.paths.test-watch = {
                wantedBy = [ "paths.target" ];
                pathConfig.PathExists = "/testpath";
              };
              systemd.services.test-watch = {
                serviceConfig = {
                  Type = "oneshot";
                  RemainAfterExit = true;
                  ExecStart = "${pkgs.coreutils}/bin/touch /testpath-modified";
                };
              };
            };

            pathModified.configuration = {
              imports = [ path.configuration ];
              systemd.paths.test-watch.pathConfig.PathExists = lib.mkForce "/testpath2";
            };

            slice.configuration = {
              systemd.slices.testslice.sliceConfig.MemoryMax = "1"; # don't allow memory allocation
              systemd.services.testservice = {
                serviceConfig = {
                  Type = "oneshot";
                  RemainAfterExit = true;
                  ExecStart = "${pkgs.coreutils}/bin/true";
                  Slice = "testslice.slice";
                };
              };
            };

            sliceModified.configuration = {
              imports = [ slice.configuration ];
              systemd.slices.testslice.sliceConfig.MemoryMax = lib.mkForce null;
            };

            dbusReload.configuration =
              { config, ... }:
              let
                dbusService =
                  {
                    "dbus" = "dbus";
                    "broker" = "dbus-broker";
                  }
                  .${config.services.dbus.implementation};
              in
              {
                # We want to make sure that stc catches this as a reload,
                # not a restart.
                systemd.services.${dbusService}.restartTriggers = [
                  (pkgs.writeText "dbus-reload-dummy" "dbus reload dummy")
                ];
              };

            generators.configuration =
              { lib, pkgs, ... }:
              {
                systemd.generators.simple-generator = pkgs.writeShellScript "simple-generator" ''
                  ${lib.getExe' pkgs.coreutils "cat"} >$1/simple-generated.service <<EOF
                  [Service]
                  ExecStart=${lib.getExe' pkgs.coreutils "sleep"} infinity
                  EOF
                '';
              };

          }
          // forPart "user" rec {
            simpleUserService.configuration = {
              systemd.user.services.usertest = {
                wantedBy = [ "default.target" ];
                serviceConfig = {
                  Type = "oneshot";
                  RemainAfterExit = true;
                  ExecStart = "${pkgs.coreutils}/bin/true";
                  ExecReload = "${pkgs.coreutils}/bin/true";
                };
              };
            };

            simpleUserServiceModified.configuration = {
              imports = [ simpleUserService.configuration ];
              systemd.user.services.usertest.serviceConfig.X-Test = "1";
            };

            simpleUserServiceNostop.configuration = {
              imports = [ simpleUserService.configuration ];
              systemd.user.services.usertest.stopIfChanged = false;
            };

            simpleUserServiceReload.configuration = {
              imports = [ simpleUserService.configuration ];
              systemd.user.services.usertest = {
                reloadIfChanged = true;
                serviceConfig.X-Test = "1";
              };
            };

            simpleUserServiceReloadTrigger.configuration = {
              imports = [ simpleUserService.configuration ];
              systemd.user.services.usertest.reloadTriggers = [ "/dev/null" ];
            };

            simpleUserServiceFailing.configuration = {
              imports = [ simpleUserService.configuration ];
              systemd.user.services.usertest.serviceConfig.ExecStart = lib.mkForce "${pkgs.coreutils}/bin/false";
            };

            # A unit that NixOS defines while a copy already exists in
            # ~/.config/systemd/user (e.g. home-manager). The home copy shadows
            # /etc, so switch-to-configuration must leave it alone.
            userServiceMigratedShadowed.configuration = {
              systemd.user.services.migrated = {
                wantedBy = [ "default.target" ];
                serviceConfig = {
                  Type = "oneshot";
                  RemainAfterExit = true;
                  ExecStart = "${pkgs.runtimeShell} -c 'echo nixos > %t/migrated-owner'";
                };
              };
            };

            # As above, but the per-user activation removes the home copy and
            # stops the unit (mimicking home-manager/sd-switch dropping it).
            # switch-to-configuration must then start the now-unmasked
            # /etc/systemd/user copy in a second pass.
            userServiceMigratedToNixos.configuration = {
              imports = [ userServiceMigratedShadowed.configuration ];
              system.userActivationScripts.fakeSdSwitch = ''
                if [ -e "$HOME/.config/systemd/user/migrated.service" ]; then
                  rm -f "$HOME/.config/systemd/user/migrated.service"
                  rm -f "$HOME/.config/systemd/user/default.target.wants/migrated.service"
                  ${pkgs.systemd}/bin/systemctl --user daemon-reload
                  ${pkgs.systemd}/bin/systemctl --user stop migrated.service || true
                fi
              '';
            };

            # As above, but the previous manager leaves the unit running instead
            # of stopping it. switch-to-configuration must restart it so the
            # /etc definition takes effect.
            userServiceMigratedToNixosNoStop.configuration = {
              imports = [ userServiceMigratedShadowed.configuration ];
              system.userActivationScripts.fakeSdSwitch = ''
                if [ -e "$HOME/.config/systemd/user/migrated.service" ]; then
                  rm -f "$HOME/.config/systemd/user/migrated.service"
                  rm -f "$HOME/.config/systemd/user/default.target.wants/migrated.service"
                  ${pkgs.systemd}/bin/systemctl --user daemon-reload
                fi
              '';
            };

            # As above, but with reloadIfChanged: pass 2 must reload, not
            # restart.
            userServiceMigratedToNixosReloadOnly.configuration = {
              imports = [ userServiceMigratedToNixosNoStop.configuration ];
              systemd.user.services.migrated = {
                reloadIfChanged = true;
                serviceConfig.ExecReload = "${pkgs.coreutils}/bin/true";
              };
            };

            # As above, but with restartIfChanged = false: pass 2 must skip it.
            userServiceMigratedToNixosNoRestart.configuration = {
              imports = [ userServiceMigratedToNixosNoStop.configuration ];
              systemd.user.services.migrated.restartIfChanged = false;
            };

            # The unit linked.service is reachable through two symlinks:
            #   /etc/systemd/user/linked.service -> $pkg/lib/systemd/user/linked.service
            #   /etc/profiles/per-user/usertest/share/systemd/user -> $pkg/share/systemd/user
            # where $pkg/lib/systemd/user is itself a symlink to $pkg/share/systemd/user.
            # The second symlink puts $pkg/share/systemd/user on systemd's search path.
            # The first one then looks like an alias of linked.service to itself, so
            # systemd ignores it and loads linked.service from the profile instead.
            linkedUserUnit.configuration =
              let
                pkg = pkgs.stdenvNoCC.mkDerivation {
                  name = "linked-user-unit";
                  dontUnpack = true;
                  installPhase = ''
                    mkdir -p $out/lib/systemd/user
                    cat > $out/lib/systemd/user/linked.service <<EOF
                    [Service]
                    Type=oneshot
                    RemainAfterExit=true
                    ExecStart=${pkgs.coreutils}/bin/true
                    EOF
                  '';
                };
              in
              {
                systemd.packages = [ pkg ];
                # Must be the only package here, or buildEnv creates a real directory.
                users.users.usertest.packages = [ pkg ];
              };

            linkedUserUnitModified.configuration = {
              imports = [ linkedUserUnit.configuration ];
              systemd.user.services.linked.serviceConfig.X-Test = "1";
            };

            symlinkedUserUnit.configuration.systemd.packages = [ (symlinkedUserUnitPackage "v1") ];

            symlinkedUserUnitBumped.configuration = {
              systemd.packages = [ (symlinkedUserUnitPackage "v2") ];
              system.userActivationScripts.dropHomeUnit = ''
                if [ -e "$HOME/drop-home-unit" ]; then
                  rm -f "$HOME/drop-home-unit" "$HOME/.config/systemd/user/symlinked.service"
                  ${pkgs.systemd}/bin/systemctl --user daemon-reload
                fi
              '';
            };

          }
          // forPart "basics" {
            no_inhibitors.configuration.system.switch.inhibitors = lib.mkForce { };

            inhibitors.configuration.system.switch.inhibitors = lib.mkForce {
              foo = "bar";
              quz = "bor";
            };

            inhibitors_changed.configuration.system.switch.inhibitors = lib.mkForce {
              foo = "baz";
              quz = "boz";
            };

            inhibitors_new.configuration.system.switch.inhibitors = lib.mkForce {
              foo = "bar";
              qux = "baz";
            };
          };
      };

    other = {
      system.switch.enable = true;
      users.mutableUsers = true;
      system.preSwitchChecks.succeeds = ''
        config="$1"
        action="$2"
        echo "this should succeed (config: $config, action: $action)"
        [ "$action" == "check" ] || [ "$action" == "test" ]
      '';
      boot.loader.grub.enable = false;
      specialisation.failingCheck.configuration.system.preSwitchChecks.failEveryTime = ''
        echo this will fail
        false
      '';
      specialisation.failingMidCheck.configuration.system.preSwitchChecks.failsInTheMiddle = ''
        echo before
        nonexistent-command
        echo after
      '';
    };
  };

  testScript =
    { nodes, ... }:
    let
      originalSystem = nodes.machine.system.build.toplevel;
      otherSystem = nodes.other.system.build.toplevel;
      machine = nodes.machine.system.build.toplevel;

      # Ensures failures pass through using pipefail, otherwise failing to
      # switch-to-configuration is hidden by the success of `tee`.
      stderrRunner = pkgs.writeScript "stderr-runner" ''
        #! ${pkgs.runtimeShell}
        set -e
        set -o pipefail
        exec env -i "$@" | tee /dev/stderr
      '';

      # Returns a comma separated representation of the given list in sorted
      # order, that matches the output format of switch-to-configuration
      sortedUnits = xs: lib.concatStringsSep ", " (builtins.sort builtins.lessThan xs);

      dbusService =
        {
          "dbus" = "dbus.service";
          "broker" = "dbus-broker.service";
        }
        .${nodes.machine.services.dbus.implementation};

      # Unit file placed in ~/.config/systemd/user to simulate a unit managed
      # by home-manager (see the userServiceMigrated* specialisations).
      homeMigratedUnit = pkgs.writeText "migrated.service" ''
        [Service]
        Type=oneshot
        RemainAfterExit=true
        ExecStart=${pkgs.runtimeShell} -c 'echo home > %t/migrated-owner'
      '';

      # Unit file placed in ~/.local/share/systemd/user (lower priority than
      # /etc) to simulate a package-shipped unit.
      dataMigratedUnit = pkgs.writeText "migrated.service" ''
        [Service]
        Type=oneshot
        RemainAfterExit=true
        ExecStart=${pkgs.runtimeShell} -c 'echo data > %t/migrated-owner'
      '';
    in
    # python
    ''
      def switch_to_specialisation(system, name, action="test", fail=False):
          if name == "":
              switcher = f"{system}/bin/switch-to-configuration"
          else:
              switcher = f"{system}/specialisation/{name}/bin/switch-to-configuration"
          return run_switch(switcher, action, fail)

      # like above but stc = switcher
      def run_switch(switcher, action="test", fail=False):
          out = machine.fail(f"{switcher} {action} 2>&1") if fail \
              else machine.succeed(f"{switcher} {action} 2>&1")
          assert_lacks(out, "switch-to-configuration line")  # Perl warnings
          return out

      def assert_contains(haystack, needle):
          if needle not in haystack:
              print("The haystack that will cause the following exception is:")
              print("---")
              print(haystack)
              print("---")
              raise Exception(f"Expected string '{needle}' was not found")

      def assert_lacks(haystack, needle):
          if needle in haystack:
              print("The haystack that will cause the following exception is:")
              print("---")
              print(haystack, end="")
              print("---")
              raise Exception(f"Unexpected string '{needle}' was found")


      machine.wait_for_unit("multi-user.target")

      machine.succeed(
          "${stderrRunner} ${originalSystem}/bin/switch-to-configuration test"
      )
      # This tests whether the /etc/os-release parser works which is a fallback
      # when /etc/NIXOS is missing. If the parser does not work, switch-to-configuration
      # would fail.
      machine.succeed("rm /etc/NIXOS")
      machine.succeed(
          "${stderrRunner} ${otherSystem}/bin/switch-to-configuration test"
      )

      boot_loader_text = "Warning: do not know how to make this configuration bootable; please enable a boot loader."

    ''
    + scriptForPart "basics" ''
      with subtest("pre-switch checks"):
          machine.succeed("${stderrRunner} ${otherSystem}/bin/switch-to-configuration check")
          out = switch_to_specialisation("${otherSystem}", "failingCheck", action="check", fail=True)
          assert_contains(out, "this will fail")
          # errexit must be honoured inside the check body
          out = switch_to_specialisation("${otherSystem}", "failingMidCheck", action="check", fail=True)
          assert_contains(out, "before")
          assert_contains(out, "Pre-switch check 'failsInTheMiddle' failed")
          assert_lacks(out, "after")

      with subtest("switch inhibitors"):
          # Start without any inhibitors
          switch_to_specialisation("${machine}", "no_inhibitors", action="switch")
          # Check that we can switch into a generation with inhibitors from one that doesn't have any
          switch_to_specialisation("${machine}", "inhibitors", action="switch")
          # Check that we cannot switch into a generation that has a different value for an existing inhibitor
          out = switch_to_specialisation("${machine}", "inhibitors_changed", action="switch", fail=True)
          assert_contains(out, "There are changes to critical components of the system")
          assert_contains(out, "foo")
          assert_contains(out, "bar")
          assert_contains(out, "baz")
          # Confirm that we can set that same generation as the new boot default
          switch_to_specialisation("${machine}", "inhibitors_changed", action="boot")
          # Confirm that dry-activate is not blocked by inhibitors
          out = switch_to_specialisation("${machine}", "inhibitors_changed", action="dry-activate")
          assert_contains(out, "Not checking switch inhibitors")
          # Check that we can switch into a new generation with new inhibitors, but same values for existing ones
          switch_to_specialisation("${machine}", "inhibitors_new", action="switch")
          # Check that we can switch back into a generation without inhibitors
          switch_to_specialisation("${machine}", "no_inhibitors", action="switch")

      with subtest("actions"):
          # boot action
          out = switch_to_specialisation("${machine}", "modifiedSystemConf", action="boot")
          assert_contains(out, boot_loader_text)
          assert_lacks(out, "activating the configuration...")  # good indicator of a system activation

          # switch action
          out = switch_to_specialisation("${machine}", "", action="switch")
          assert_contains(out, boot_loader_text)
          assert_contains(out, "activating the configuration...")  # good indicator of a system activation

          # test and dry-activate actions are tested further down below

          # invalid action fails the script
          switch_to_specialisation("${machine}", "", action="broken-action", fail=True)
          # no action fails the script
          assert "Usage:" in machine.fail("${machine}/bin/switch-to-configuration 2>&1")

      with subtest("init interface version"):
          # Do not try to switch to an invalid init interface version
          assert "incompatible" in switch_to_specialisation("${machine}", "brokenInitInterface", fail=True)

      with subtest("systemd restarts"):
          # systemd is restarted when its system.conf changes
          out = switch_to_specialisation("${machine}", "modifiedSystemConf")
          assert_contains(out, "restarting systemd...")

      with subtest("continuing from an aborted switch"):
          # An aborted switch will write into a file what it tried to start
          # and a second switch should continue from this
          machine.succeed("echo ${dbusService} > /run/nixos/start-list")
          out = switch_to_specialisation("${machine}", "modifiedSystemConf")
          assert_contains(out, "starting the following units: ${dbusService}\n")

      with subtest("aborts on already locked lock file"):
          (exitcode, _) = machine.execute(
              'flock -x --nb /run/nixos/switch-to-configuration.lock -c "${otherSystem}/bin/switch-to-configuration test"',
              timeout=5
          )
          # See man timeout, exit codes above 124 come from the timeout command
          # We want to make sure that stc actually exited with an error code,
          # if instead we hit the timeout, then it means that stc hangs, which is
          # what we don't want
          # TODO: We cannot match on the exact exit code since it's not consistent between
          # stc and stc-ng, since errno/last_os_error is not a very stable interface,
          # we should probably get rid of that in stc-ng once we got rid of the
          # perl implementation
          assert exitcode < 124, \
            "switch-to-configuration did not abort as expected, " + \
            f"probably it timed out instead (exit code: {exitcode}), 124 means timeout"

      with subtest("fstab mounts"):
          switch_to_specialisation("${machine}", "")
          # add a mountpoint
          out = switch_to_specialisation("${machine}", "addedMount")
          assert_lacks(out, "stopping the following units:")
          assert_lacks(out, "NOT restarting the following changed units:")
          assert_lacks(out, "\nrestarting the following units:")
          assert_lacks(out, "\nstarting the following units:")
          assert_contains(out, "the following new units were started: test.mount\n")
          # we can start inactive mounts
          machine.succeed("systemctl stop test.mount")
          out = switch_to_specialisation("${machine}", "addedMount")
          assert_lacks(out, "stopping the following units:")
          assert_lacks(out, "NOT restarting the following changed units:")
          assert_lacks(out, "\nrestarting the following units:")
          assert_lacks(out, "\nstarting the following units:")
          assert_contains(out, "the following new units were started: local-fs.target, test.mount\n")
          # modify the mountpoint's options
          out = switch_to_specialisation("${machine}", "addedMountOptsModified")
          assert_lacks(out, "stopping the following units:")
          assert_lacks(out, "NOT restarting the following changed units:")
          assert_contains(out, "reloading the following units: test.mount\n")
          assert_lacks(out, "\nrestarting the following units:")
          assert_lacks(out, "\nstarting the following units:")
          assert_lacks(out, "the following new units were started:")
          # modify the device
          out = switch_to_specialisation("${machine}", "addedMountDevModified")
          assert_lacks(out, "stopping the following units:")
          assert_lacks(out, "NOT restarting the following changed units:")
          assert_lacks(out, "reloading the following units:")
          assert_contains(out, "\nrestarting the following units: test.mount\n")
          assert_lacks(out, "\nstarting the following units:")
          assert_lacks(out, "the following new units were started:")
          # modify both
          out = switch_to_specialisation("${machine}", "addedMount")
          assert_lacks(out, "stopping the following units:")
          assert_lacks(out, "NOT restarting the following changed units:")
          assert_lacks(out, "reloading the following units:")
          assert_contains(out, "\nrestarting the following units: test.mount\n")
          assert_lacks(out, "\nstarting the following units:")
          assert_lacks(out, "the following new units were started:")
          # remove the mount
          out = switch_to_specialisation("${machine}", "")
          assert_contains(out, "stopping the following units: test.mount\n")
          assert_lacks(out, "NOT restarting the following changed units:")
          assert_lacks(out, "reloading the following units:")
          assert_lacks(out, "\nrestarting the following units:")
          assert_lacks(out, "\nstarting the following units:")
          assert_lacks(out, "the following new units were started:")
          # change something about the / mount
          out = switch_to_specialisation("${machine}", "storeMountModified")
          assert_lacks(out, "stopping the following units:")
          assert_contains(out, "NOT restarting the following changed units: -.mount")
          assert_lacks(out, "reloading the following units:")
          assert_lacks(out, "\nrestarting the following units:")
          assert_lacks(out, "\nstarting the following units:")
          assert_lacks(out, "the following new units were started:")
          # add an automount
          out = switch_to_specialisation("${machine}", "automount")
          assert_lacks(out, "stopping the following units:")
          assert_lacks(out, "\nrestarting the following units:")
          assert_lacks(out, "\nstarting the following units:")
          assert_contains(out, "the following new units were started: testauto.automount\n")
          # remove the automount
          out = switch_to_specialisation("${machine}", "")
          assert_contains(out, "stopping the following units: testauto.automount\n")
          assert_lacks(out, "reloading the following units:")
          assert_lacks(out, "\nrestarting the following units:")
          assert_lacks(out, "\nstarting the following units:")
          assert_lacks(out, "the following new units were started:")

      with subtest("swaps"):
          # add a swap
          out = switch_to_specialisation("${machine}", "swap")
          assert_lacks(out, "stopping the following units:")
          assert_lacks(out, "NOT restarting the following changed units:")
          assert_lacks(out, "reloading the following units:")
          assert_lacks(out, "\nrestarting the following units:")
          assert_lacks(out, "\nstarting the following units:")
          assert_contains(out, "the following new units were started: swapfile.swap")
          # remove it
          out = switch_to_specialisation("${machine}", "")
          assert_contains(out, "stopping swap device: /swapfile")
          assert_lacks(out, "stopping the following units:")
          assert_lacks(out, "NOT restarting the following changed units:")
          assert_lacks(out, "reloading the following units:")
          assert_lacks(out, "\nrestarting the following units:")
          assert_lacks(out, "\nstarting the following units:")
          assert_lacks(out, "the following new units were started:")

    ''
    + scriptForPart "services" ''
      with subtest("services"):
          switch_to_specialisation("${machine}", "")
          # Nothing happens when nothing is changed
          out = switch_to_specialisation("${machine}", "")
          assert_lacks(out, "stopping the following units:")
          assert_lacks(out, "NOT restarting the following changed units:")
          assert_lacks(out, "reloading the following units:")
          assert_lacks(out, "\nrestarting the following units:")
          assert_lacks(out, "\nstarting the following units:")
          assert_lacks(out, "the following new units were started:")

          # Start a simple service
          out = switch_to_specialisation("${machine}", "simpleService")
          assert_lacks(out, boot_loader_text)  # test does not install a bootloader
          assert_lacks(out, "stopping the following units:")
          assert_lacks(out, "NOT restarting the following changed units:")
          assert_lacks(out, "reloading the following units:")
          assert_lacks(out, "\nrestarting the following units:")
          assert_lacks(out, "\nstarting the following units:")
          assert_contains(out, "the following new units were started: test.service\n")

          # Not changing anything doesn't do anything
          out = switch_to_specialisation("${machine}", "simpleService")
          assert_lacks(out, "stopping the following units:")
          assert_lacks(out, "NOT restarting the following changed units:")
          assert_lacks(out, "reloading the following units:")
          assert_lacks(out, "\nrestarting the following units:")
          assert_lacks(out, "\nstarting the following units:")
          assert_lacks(out, "the following new units were started:")

          # Only changing the description does nothing
          out = switch_to_specialisation("${machine}", "simpleServiceDifferentDescription")
          assert_lacks(out, "stopping the following units:")
          assert_lacks(out, "NOT restarting the following changed units:")
          assert_lacks(out, "reloading the following units:")
          assert_lacks(out, "\nrestarting the following units:")
          assert_lacks(out, "\nstarting the following units:")
          assert_lacks(out, "the following new units were started:")

          # Restart the simple service
          out = switch_to_specialisation("${machine}", "simpleServiceModified")
          assert_contains(out, "stopping the following units: test.service\n")
          assert_lacks(out, "NOT restarting the following changed units:")
          assert_lacks(out, "reloading the following units:")
          assert_lacks(out, "\nrestarting the following units:")
          assert_contains(out, "\nstarting the following units: test.service\n")
          assert_lacks(out, "the following new units were started:")

          # Restart the service with stopIfChanged=false
          out = switch_to_specialisation("${machine}", "simpleServiceNostop")
          assert_lacks(out, "stopping the following units:")
          assert_lacks(out, "NOT restarting the following changed units:")
          assert_lacks(out, "reloading the following units:")
          assert_contains(out, "\nrestarting the following units: test.service\n")
          assert_lacks(out, "\nstarting the following units:")
          assert_lacks(out, "the following new units were started:")

          # Reload the service with reloadIfChanged=true
          out = switch_to_specialisation("${machine}", "simpleServiceReload")
          assert_lacks(out, "stopping the following units:")
          assert_lacks(out, "NOT restarting the following changed units:")
          assert_contains(out, "reloading the following units: test.service\n")
          assert_lacks(out, "\nrestarting the following units:")
          assert_lacks(out, "\nstarting the following units:")
          assert_lacks(out, "the following new units were started:")

          # Nothing happens when restartIfChanged=false
          out = switch_to_specialisation("${machine}", "simpleServiceNorestart")
          assert_lacks(out, "stopping the following units:")
          assert_contains(out, "NOT restarting the following changed units: test.service\n")
          assert_lacks(out, "reloading the following units:")
          assert_lacks(out, "\nrestarting the following units:")
          assert_lacks(out, "\nstarting the following units:")
          assert_lacks(out, "the following new units were started:")

          # Dry mode shows different messages
          out = switch_to_specialisation("${machine}", "simpleService", action="dry-activate")
          assert_lacks(out, "stopping the following units:")
          assert_lacks(out, "NOT restarting the following changed units:")
          assert_lacks(out, "reloading the following units:")
          assert_lacks(out, "\nrestarting the following units:")
          assert_lacks(out, "\nstarting the following units:")
          assert_lacks(out, "the following new units were started:")
          assert_contains(out, "would start the following units: test.service\n")

          out = switch_to_specialisation("${machine}", "", action="test")

          # Ensure the service can be started when the activation script isn't in toplevel
          # This is a lot like "Start a simple service", except activation-only deps could be gc-ed
          out = run_switch("${nodes.machine.specialisation.simpleServiceSeparateActivationScript.configuration.system.build.separateActivationScript}/bin/switch-to-configuration");
          assert_lacks(out, boot_loader_text)  # test does not install a bootloader
          assert_lacks(out, "stopping the following units:")
          assert_lacks(out, "NOT restarting the following changed units:")
          assert_lacks(out, "reloading the following units:")
          assert_lacks(out, "\nrestarting the following units:")
          assert_lacks(out, "\nstarting the following units:")
          assert_contains(out, "the following new units were started: test.service\n")
          machine.succeed("! test -e /run/current-system/activate")
          machine.succeed("! test -e /run/current-system/dry-activate")
          machine.succeed("! test -e /run/current-system/bin/switch-to-configuration")

          # Ensure units with multiline values work
          out = switch_to_specialisation("${machine}", "unitWithMultilineValue")
          assert_lacks(out, "NOT restarting the following changed units:")
          assert_lacks(out, "reloading the following units:")
          assert_lacks(out, "restarting the following units:")
          assert_lacks(out, "the following new units were started:")
          assert_contains(out, "starting the following units: test.service")

          # Ensure \ works in unit names
          out = switch_to_specialisation("${machine}", "unitWithBackslash")
          assert_lacks(out, "NOT restarting the following changed units:")
          assert_lacks(out, "reloading the following units:")
          assert_lacks(out, "\nrestarting the following units:")
          assert_lacks(out, "\nstarting the following units:")
          assert_contains(out, "the following new units were started: escaped\\x2ddash.service\n")

          out = switch_to_specialisation("${machine}", "unitWithBackslashModified")
          assert_contains(out, "stopping the following units: escaped\\x2ddash.service\n")
          assert_lacks(out, "NOT restarting the following changed units:")
          assert_lacks(out, "reloading the following units:")
          assert_lacks(out, "\nrestarting the following units:")
          assert_contains(out, "\nstarting the following units: escaped\\x2ddash.service\n")
          assert_lacks(out, "the following new units were started:")

          # Ensure units can start with a dash
          out = switch_to_specialisation("${machine}", "unitStartingWithDash")
          assert_contains(out, "stopping the following units: escaped\\x2ddash.service\n")
          assert_lacks(out, "NOT restarting the following changed units:")
          assert_lacks(out, "reloading the following units:")
          assert_lacks(out, "\nrestarting the following units:")
          assert_lacks(out, "\nstarting the following units:")
          assert_contains(out, "the following new units were started: -.service\n")

          # The regression only occurs when reloading units
          out = switch_to_specialisation("${machine}", "unitStartingWithDashModified")
          assert_lacks(out, "stopping the following units:")
          assert_lacks(out, "NOT restarting the following changed units:")
          assert_contains(out, "reloading the following units: -.service")
          assert_lacks(out, "\nrestarting the following units:")
          assert_lacks(out, "\nstarting the following units:")
          assert_lacks(out, "the following new units were started:")

          # Ensure units that require changed units are properly reloaded
          out = switch_to_specialisation("${machine}", "unitWithRequirement")
          assert_contains(out, "stopping the following units: -.service\n")
          assert_lacks(out, "NOT restarting the following changed units:")
          assert_lacks(out, "reloading the following units:")
          assert_lacks(out, "\nrestarting the following units:")
          assert_lacks(out, "\nstarting the following units:")
          assert_contains(out, "the following new units were started: required-service.service, test-service.service\n")

          out = switch_to_specialisation("${machine}", "unitWithRequirementModified")
          assert_contains(out, "stopping the following units: required-service.service\n")
          assert_lacks(out, "NOT restarting the following changed units:")
          assert_lacks(out, "reloading the following units:")
          assert_lacks(out, "\nrestarting the following units:")
          assert_contains(out, "\nstarting the following units: required-service.service, test-service.service\n")
          assert_lacks(out, "the following new units were started:")

          # Unless the unit asks to be not restarted
          out = switch_to_specialisation("${machine}", "unitWithRequirementModifiedNostart")
          assert_contains(out, "stopping the following units: required-service.service\n")
          assert_lacks(out, "NOT restarting the following changed units:")
          assert_lacks(out, "reloading the following units:")
          assert_lacks(out, "\nrestarting the following units:")
          assert_contains(out, "\nstarting the following units: required-service.service\n")
          assert_lacks(out, "the following new units were started:")

          # Ensure templated units are restarted when the base unit changes
          switch_to_specialisation("${machine}", "unitWithTemplate")
          out = switch_to_specialisation("${machine}", "unitWithTemplateModified")
          assert_contains(out, "stopping the following units: instantiated@one.service, instantiated@two.service\n")
          assert_lacks(out, "NOT restarting the following changed units:")
          assert_lacks(out, "reloading the following units:")
          assert_lacks(out, "\nrestarting the following units:")
          assert_contains(out, "\nstarting the following units: instantiated@one.service, instantiated@two.service\n")
          assert_lacks(out, "the following new units were started:")

      with subtest("failing units"):
          # Let the simple service fail
          switch_to_specialisation("${machine}", "simpleServiceModified")
          out = switch_to_specialisation("${machine}", "simpleServiceFailing", fail=True)
          assert_contains(out, "stopping the following units: test.service\n")
          assert_lacks(out, "NOT restarting the following changed units:")
          assert_lacks(out, "reloading the following units:")
          assert_lacks(out, "\nrestarting the following units:")
          assert_contains(out, "\nstarting the following units: test.service\n")
          assert_lacks(out, "the following new units were started:")
          assert_contains(out, "warning: the following units failed: test.service\n")
          assert_contains(out, "Main PID:")  # output of systemctl

          # A unit that gets into autorestart without failing is not treated as failed
          out = switch_to_specialisation("${machine}", "autorestartService")
          assert_lacks(out, "stopping the following units:")
          assert_lacks(out, "NOT restarting the following changed units:")
          assert_lacks(out, "reloading the following units:")
          assert_lacks(out, "\nrestarting the following units:")
          assert_lacks(out, "\nstarting the following units:")
          assert_contains(out, "the following new units were started: autorestart.service\n")
          machine.systemctl('stop autorestart.service')  # cancel the 20y timer

          # Switching to the same system should do nothing (especially not treat the unit as failed)
          out = switch_to_specialisation("${machine}", "autorestartService")
          assert_lacks(out, "stopping the following units:")
          assert_lacks(out, "NOT restarting the following changed units:")
          assert_lacks(out, "reloading the following units:")
          assert_lacks(out, "\nrestarting the following units:")
          assert_lacks(out, "\nstarting the following units:")
          assert_contains(out, "the following new units were started: autorestart.service\n")
          machine.systemctl('stop autorestart.service')  # cancel the 20y timer

          # If systemd thinks the unit has failed and is in autorestart, we should show it as failed
          out = switch_to_specialisation("${machine}", "autorestartServiceFailing", fail=True)
          assert_lacks(out, "stopping the following units:")
          assert_lacks(out, "NOT restarting the following changed units:")
          assert_lacks(out, "reloading the following units:")
          assert_lacks(out, "\nrestarting the following units:")
          assert_lacks(out, "\nstarting the following units:")
          assert_lacks(out, "the following new units were started:")
          assert_contains(out, "warning: the following units failed: autorestart.service\n")
          assert_contains(out, "Main PID:")  # output of systemctl

      with subtest("unit file parser"):
          # Switch to a well-known state
          switch_to_specialisation("${machine}", "simpleServiceNostop")

          # Add a section
          out = switch_to_specialisation("${machine}", "simpleServiceWithExtraSection")
          assert_lacks(out, "stopping the following units:")
          assert_lacks(out, "NOT restarting the following changed units:")
          assert_lacks(out, "reloading the following units:")
          assert_contains(out, "\nrestarting the following units: test.service\n")
          assert_lacks(out, "\nstarting the following units:")
          assert_lacks(out, "the following new units were started:")

          # Rename it
          out = switch_to_specialisation("${machine}", "simpleServiceWithExtraSectionOtherName")
          assert_lacks(out, "stopping the following units:")
          assert_lacks(out, "NOT restarting the following changed units:")
          assert_lacks(out, "reloading the following units:")
          assert_contains(out, "\nrestarting the following units: test.service\n")
          assert_lacks(out, "\nstarting the following units:")
          assert_lacks(out, "the following new units were started:")

          # Remove it
          out = switch_to_specialisation("${machine}", "simpleServiceNostop")
          assert_lacks(out, "stopping the following units:")
          assert_lacks(out, "NOT restarting the following changed units:")
          assert_lacks(out, "reloading the following units:")
          assert_contains(out, "\nrestarting the following units: test.service\n")
          assert_lacks(out, "\nstarting the following units:")
          assert_lacks(out, "the following new units were started:")

          # [Install] section is ignored
          out = switch_to_specialisation("${machine}", "simpleServiceWithInstallSection")
          assert_lacks(out, "stopping the following units:")
          assert_lacks(out, "NOT restarting the following changed units:")
          assert_lacks(out, "reloading the following units:")
          assert_lacks(out, "\nrestarting the following units:")
          assert_lacks(out, "\nstarting the following units:")
          assert_lacks(out, "the following new units were started:")

          # Add a key
          out = switch_to_specialisation("${machine}", "simpleServiceWithExtraKey")
          assert_lacks(out, "stopping the following units:")
          assert_lacks(out, "NOT restarting the following changed units:")
          assert_lacks(out, "reloading the following units:")
          assert_contains(out, "\nrestarting the following units: test.service\n")
          assert_lacks(out, "\nstarting the following units:")
          assert_lacks(out, "the following new units were started:")

          # Change its value
          out = switch_to_specialisation("${machine}", "simpleServiceWithExtraKeyOtherValue")
          assert_lacks(out, "stopping the following units:")
          assert_lacks(out, "NOT restarting the following changed units:")
          assert_lacks(out, "reloading the following units:")
          assert_contains(out, "\nrestarting the following units: test.service\n")
          assert_lacks(out, "\nstarting the following units:")
          assert_lacks(out, "the following new units were started:")

          # Rename it
          out = switch_to_specialisation("${machine}", "simpleServiceWithExtraKeyOtherName")
          assert_lacks(out, "stopping the following units:")
          assert_lacks(out, "NOT restarting the following changed units:")
          assert_lacks(out, "reloading the following units:")
          assert_contains(out, "\nrestarting the following units: test.service\n")
          assert_lacks(out, "\nstarting the following units:")
          assert_lacks(out, "the following new units were started:")

          # Remove it
          out = switch_to_specialisation("${machine}", "simpleServiceNostop")
          assert_lacks(out, "stopping the following units:")
          assert_lacks(out, "NOT restarting the following changed units:")
          assert_lacks(out, "reloading the following units:")
          assert_contains(out, "\nrestarting the following units: test.service\n")
          assert_lacks(out, "\nstarting the following units:")
          assert_lacks(out, "the following new units were started:")

          # Add a reload trigger
          out = switch_to_specialisation("${machine}", "simpleServiceReloadTrigger")
          assert_lacks(out, "stopping the following units:")
          assert_lacks(out, "NOT restarting the following changed units:")
          assert_contains(out, "reloading the following units: test.service\n")
          assert_lacks(out, "\nrestarting the following units:")
          assert_lacks(out, "\nstarting the following units:")
          assert_lacks(out, "the following new units were started:")

          # Modify the reload trigger
          out = switch_to_specialisation("${machine}", "simpleServiceReloadTriggerModified")
          assert_lacks(out, "stopping the following units:")
          assert_lacks(out, "NOT restarting the following changed units:")
          assert_contains(out, "reloading the following units: test.service\n")
          assert_lacks(out, "\nrestarting the following units:")
          assert_lacks(out, "\nstarting the following units:")
          assert_lacks(out, "the following new units were started:")

          # Modify the reload trigger and something else
          out = switch_to_specialisation("${machine}", "simpleServiceReloadTriggerModifiedAndSomethingElse")
          assert_lacks(out, "stopping the following units:")
          assert_lacks(out, "NOT restarting the following changed units:")
          assert_lacks(out, "reloading the following units:")
          assert_contains(out, "\nrestarting the following units: test.service\n")
          assert_lacks(out, "\nstarting the following units:")
          assert_lacks(out, "the following new units were started:")

          # Remove the reload trigger
          out = switch_to_specialisation("${machine}", "simpleServiceReloadTriggerModifiedSomethingElse")
          assert_lacks(out, "stopping the following units:")
          assert_lacks(out, "NOT restarting the following changed units:")
          assert_lacks(out, "reloading the following units:")
          assert_lacks(out, "\nrestarting the following units:")
          assert_lacks(out, "\nstarting the following units:")
          assert_lacks(out, "the following new units were started:")

      with subtest("restart and reload by activation script"):
          switch_to_specialisation("${machine}", "simpleServiceNorestart")
          out = switch_to_specialisation("${machine}", "restart-and-reload-by-activation-script")
          assert_contains(out, "stopping the following units: test.service\n")
          assert_lacks(out, "NOT restarting the following changed units:")
          assert_lacks(out, "reloading the following units:")
          assert_lacks(out, "restarting the following units:")
          assert_contains(out, "\nstarting the following units: ${
            sortedUnits [
              "no-restart-service.service"
              "reload-triggers-and-restart-by-as.service"
              "simple-reload-service.service"
              "simple-restart-service.service"
              "simple-service.service"
              "templated-no-restart-service@instance.service"
              "templated-reload-triggers-and-restart-by-as@instance.service"
              "templated-simple-reload-service@instance.service"
              "templated-simple-restart-service@instance.service"
              "templated-simple-service@instance.service"
            ]
          }\n")
          assert_contains(out, "the following new units were started: ${
            sortedUnits [
              "no-restart-service.service"
              "reload-triggers-and-restart-by-as.service"
              "reload-triggers-and-restart.service"
              "reload-triggers.service"
              "simple-reload-service.service"
              "simple-restart-service.service"
              "simple-service.service"
              "system-templated\\\\x2dno\\\\x2drestart\\\\x2dservice.slice"
              "system-templated\\\\x2dreload\\\\x2dtriggers.slice"
              "system-templated\\\\x2dreload\\\\x2dtriggers\\\\x2dand\\\\x2drestart.slice"
              "system-templated\\\\x2dreload\\\\x2dtriggers\\\\x2dand\\\\x2drestart\\\\x2dby\\\\x2das.slice"
              "system-templated\\\\x2dsimple\\\\x2dreload\\\\x2dservice.slice"
              "system-templated\\\\x2dsimple\\\\x2drestart\\\\x2dservice.slice"
              "system-templated\\\\x2dsimple\\\\x2dservice.slice"
              "templated-no-restart-service@instance.service"
              "templated-reload-triggers-and-restart-by-as@instance.service"
              "templated-reload-triggers-and-restart@instance.service"
              "templated-reload-triggers@instance.service"
              "templated-simple-reload-service@instance.service"
              "templated-simple-restart-service@instance.service"
              "templated-simple-service@instance.service"
            ]
          }\n")
          # Switch to the same system where the example services get restarted
          # and reloaded by the activation script
          out = switch_to_specialisation("${machine}", "restart-and-reload-by-activation-script")
          assert_lacks(out, "stopping the following units:")
          assert_lacks(out, "NOT restarting the following changed units:")
          assert_contains(out, "reloading the following units: ${
            sortedUnits [
              "reload-triggers-and-restart.service"
              "reload-triggers.service"
              "simple-reload-service.service"
              "templated-reload-triggers-and-restart@instance.service"
              "templated-reload-triggers@instance.service"
              "templated-simple-reload-service@instance.service"
            ]
          }\n")
          assert_contains(out, "restarting the following units: ${
            sortedUnits [
              "reload-triggers-and-restart-by-as.service"
              "simple-restart-service.service"
              "simple-service.service"
              "templated-reload-triggers-and-restart-by-as@instance.service"
              "templated-simple-restart-service@instance.service"
              "templated-simple-service@instance.service"
            ]
          }\n")
          assert_lacks(out, "\nstarting the following units:")
          assert_lacks(out, "the following new units were started:")
          # Switch to the same system and see if the service gets restarted when it's modified
          # while the fact that it's supposed to be reloaded by the activation script is ignored.
          out = switch_to_specialisation("${machine}", "restart-and-reload-by-activation-script-modified")
          assert_lacks(out, "stopping the following units:")
          assert_lacks(out, "NOT restarting the following changed units:")
          assert_contains(out, "reloading the following units: ${
            sortedUnits [
              "reload-triggers.service"
              "simple-reload-service.service"
              "templated-reload-triggers@instance.service"
              "templated-simple-reload-service@instance.service"
            ]
          }\n")
          assert_contains(out, "restarting the following units: ${
            sortedUnits [
              "reload-triggers-and-restart-by-as.service"
              "reload-triggers-and-restart.service"
              "simple-restart-service.service"
              "simple-service.service"
              "templated-reload-triggers-and-restart-by-as@instance.service"
              "templated-reload-triggers-and-restart@instance.service"
              "templated-simple-restart-service@instance.service"
              "templated-simple-service@instance.service"
            ]
          }\n")
          assert_lacks(out, "\nstarting the following units:")
          assert_lacks(out, "the following new units were started:")
          # The same, but in dry mode
          out = switch_to_specialisation("${machine}", "restart-and-reload-by-activation-script", action="dry-activate")
          assert_lacks(out, "would stop the following units:")
          assert_lacks(out, "would NOT stop the following changed units:")
          assert_contains(out, "would reload the following units: ${
            sortedUnits [
              "reload-triggers.service"
              "simple-reload-service.service"
              "templated-reload-triggers@instance.service"
              "templated-simple-reload-service@instance.service"
            ]
          }\n")
          assert_contains(out, "would restart the following units: ${
            sortedUnits [
              "reload-triggers-and-restart-by-as.service"
              "reload-triggers-and-restart.service"
              "simple-restart-service.service"
              "simple-service.service"
              "templated-reload-triggers-and-restart-by-as@instance.service"
              "templated-reload-triggers-and-restart@instance.service"
              "templated-simple-restart-service@instance.service"
              "templated-simple-service@instance.service"
            ]
          }\n")
          assert_lacks(out, "\nwould start the following units:")

    ''
    + scriptForPart "units" ''
      switch_to_specialisation("${machine}", "")

      with subtest("cycle"):
          with subtest("switch to problematic config"):
              out = switch_to_specialisation("${machine}", "cycle0")
              t.assertIn("the following new units were started: a.service, b.service", out)
              machine.wait_for_unit("b.service")
              out = switch_to_specialisation("${machine}", "cycle", fail=True)
              t.assertIn("Trying to start individually", out)
              t.assertIn("Failed to start system units: Transaction order is cyclic. See system logs for details.", out)
              t.assertIn("stopping the following units: a.service, b.service, openssh.service", out)
              machine.wait_for_unit("openssh.service")
              machine.require_unit_state("a.service", "inactive")
              machine.require_unit_state("b.service", "inactive")

          with subtest("switch from problematic config"):
              out = switch_to_specialisation("${machine}", "cycle0")
              t.assertIn("the following new units were started: a.service, b.service", out)
              machine.wait_for_unit("openssh.service")
              machine.wait_for_unit("a.service")
              machine.wait_for_unit("b.service")

      with subtest("socket-activated services"):
          # Socket-activated services don't get started, just the socket
          machine.fail("[ -S /run/test.sock ]")
          out = switch_to_specialisation("${machine}", "simple-socket")
          # assert_lacks(out, "stopping the following units:") not relevant
          assert_lacks(out, "NOT restarting the following changed units:")
          assert_lacks(out, "reloading the following units:")
          assert_lacks(out, "\nrestarting the following units:")
          assert_lacks(out, "\nstarting the following units:")
          assert_contains(out, "the following new units were started: socket-activated.socket\n")
          machine.succeed("[ -S /run/test.sock ]")

          # Changing a non-activated service does nothing
          out = switch_to_specialisation("${machine}", "simple-socket-service-modified")
          assert_lacks(out, "stopping the following units:")
          assert_lacks(out, "NOT restarting the following changed units:")
          assert_lacks(out, "reloading the following units:")
          assert_lacks(out, "\nrestarting the following units:")
          assert_lacks(out, "\nstarting the following units:")
          assert_lacks(out, "the following new units were started:")
          machine.succeed("[ -S /run/test.sock ]")
          # The unit is properly activated when the socket is accessed
          if machine.succeed("socat - UNIX-CONNECT:/run/test.sock") != "hello":
              raise Exception("Socket was not properly activated")  # idk how that would happen tbh

          # Changing an activated service with stopIfChanged=false restarts the service
          out = switch_to_specialisation("${machine}", "simple-socket")
          assert_lacks(out, "stopping the following units:")
          assert_lacks(out, "NOT restarting the following changed units:")
          assert_lacks(out, "reloading the following units:")
          assert_contains(out, "\nrestarting the following units: socket-activated.service\n")
          assert_lacks(out, "\nstarting the following units:")
          assert_lacks(out, "the following new units were started:")
          machine.succeed("[ -S /run/test.sock ]")
          # Socket-activation of the unit still works
          if machine.succeed("socat - UNIX-CONNECT:/run/test.sock") != "hello":
              raise Exception("Socket was not properly activated after the service was restarted")

          # Changing an activated service with stopIfChanged=true stops the service and
          # socket and starts the socket
          out = switch_to_specialisation("${machine}", "simple-socket-stop-if-changed")
          assert_contains(out, "stopping the following units: socket-activated.service, socket-activated.socket\n")
          assert_lacks(out, "NOT restarting the following changed units:")
          assert_lacks(out, "reloading the following units:")
          assert_lacks(out, "\nrestarting the following units:")
          assert_contains(out, "\nstarting the following units: socket-activated.socket\n")
          assert_lacks(out, "the following new units were started:")
          machine.succeed("[ -S /run/test.sock ]")
          # Socket-activation of the unit still works
          if machine.succeed("socat - UNIX-CONNECT:/run/test.sock") != "hello":
              raise Exception("Socket was not properly activated after the service was restarted")

          # Changing a reload trigger of a socket-activated unit only reloads it
          out = switch_to_specialisation("${machine}", "simple-socket-stop-if-changed-and-reloadtrigger")
          assert_lacks(out, "stopping the following units:")
          assert_lacks(out, "NOT restarting the following changed units:")
          assert_contains(out, "reloading the following units: socket-activated.service\n")
          assert_lacks(out, "\nrestarting the following units:")
          assert_lacks(out, "\nstarting the following units: socket-activated.socket")
          assert_lacks(out, "the following new units were started:")
          machine.succeed("[ -S /run/test.sock ]")
          # Socket-activation of the unit still works
          if machine.succeed("socat - UNIX-CONNECT:/run/test.sock") != "hello":
              raise Exception("Socket was not properly activated after the service was restarted")

          # A service transitioning to socket activation is not started directly,
          # it's left for the newly started socket to activate on demand
          switch_to_specialisation("${machine}", "socket-activated-without-socket")
          machine.succeed("systemctl is-active socket-activated.service")
          out = switch_to_specialisation("${machine}", "simple-socket-stop-if-changed")
          assert_contains(out, "stopping the following units: socket-activated.service\n")
          assert_lacks(out, "\nstarting the following units:")
          assert_contains(out, "the following new units were started: socket-activated.socket\n")
          machine.succeed("[ -S /run/test.sock ]")
          if machine.succeed("socat - UNIX-CONNECT:/run/test.sock") != "hello":
              raise Exception("Socket was not properly activated after the transition")

      with subtest("socket-activated services with Accept=yes"):
          # Socket-activated services don't get started, just the socket
          machine.fail("[ -S /run/accept-test.sock ]")
          out = switch_to_specialisation("${machine}", "accept-socket")
          assert_contains(out, "the following new units were started: accept-socket.socket\n")
          machine.succeed("[ -S /run/accept-test.sock ]")

          # Hold a connection open so a per-connection instance keeps running
          machine.succeed("socat EXEC:'sleep infinity' UNIX-CONNECT:/run/accept-test.sock >&2 &")
          instance = machine.wait_until_succeeds(
              "systemctl list-units --no-legend --state=running 'accept-socket@*.service' "
              + "| grep -m1 -o 'accept-socket@[^ ]*\\.service'"
          ).strip()

          # Changing the templated service must stop the running instance and
          # restart the socket instead of (re)starting the per-connection
          # instance, which cannot be started without a connection socket
          out = switch_to_specialisation("${machine}", "accept-socket-service-modified")
          assert_contains(out, "stopping the following units:")
          assert_contains(out, instance)
          assert_contains(out, "accept-socket.socket")
          assert_contains(out, "\nstarting the following units: accept-socket.socket\n")
          assert_lacks(out, "NOT restarting the following changed units:")
          assert_lacks(out, "\nrestarting the following units:")
          # The per-connection instance must not be (re)started
          starting = out[out.index("\nstarting the following units:") :]
          assert instance not in starting, f"instance {instance} should not be (re)started"
          # Socket-activation of the unit still works
          if machine.succeed("socat - UNIX-CONNECT:/run/accept-test.sock </dev/null") != "hello":
              raise Exception("Socket was not properly activated after the service was changed")

      with subtest("mounts"):
          switch_to_specialisation("${machine}", "mount")
          out = machine.succeed("mount | grep 'on /testmount'")
          assert_contains(out, "size=1024k")
          # We can start inactive mounts
          machine.succeed("systemctl stop testmount.mount")
          out = switch_to_specialisation("${machine}", "mount")
          assert_lacks(out, "stopping the following units:")
          assert_lacks(out, "NOT restarting the following changed units:")
          assert_lacks(out, "reloading the following units")
          assert_lacks(out, "restarting the following units:")
          assert_lacks(out, "starting the following units:")
          assert_contains(out, "the following new units were started: testmount.mount\n")
          # Changing options reloads the unit
          out = switch_to_specialisation("${machine}", "mountOptionsModified")
          assert_lacks(out, "stopping the following units:")
          assert_lacks(out, "NOT restarting the following changed units:")
          assert_contains(out, "reloading the following units: testmount.mount\n")
          assert_lacks(out, "\nrestarting the following units:")
          assert_lacks(out, "\nstarting the following units:")
          assert_lacks(out, "the following new units were started:")
          # It changed
          out = machine.succeed("mount | grep 'on /testmount'")
          assert_contains(out, "size=10240k")
          # Changing anything but `Options=` restarts the unit
          out = switch_to_specialisation("${machine}", "mountModified")
          assert_lacks(out, "stopping the following units:")
          assert_lacks(out, "NOT restarting the following changed units:")
          assert_lacks(out, "reloading the following units:")
          assert_contains(out, "\nrestarting the following units: testmount.mount\n")
          assert_lacks(out, "\nstarting the following units:")
          assert_lacks(out, "the following new units were started:")
          # It changed
          out = machine.succeed("mount | grep 'on /testmount'")
          assert_contains(out, "ramfs")

      with subtest("timers"):
          switch_to_specialisation("${machine}", "timer")
          out = machine.succeed("systemctl show test-timer.timer")
          assert_contains(out, "OnCalendar=2014-03-25 02:59:56 UTC")
          out = switch_to_specialisation("${machine}", "timerModified")
          assert_lacks(out, "stopping the following units:")
          assert_lacks(out, "NOT restarting the following units:")
          assert_lacks(out, "reloading the following units:")
          assert_contains(out, "\nrestarting the following units: test-timer.timer\n")
          assert_lacks(out, "\nstarting the following units:")
          assert_lacks(out, "the following new units were started:")
          # It changed
          out = machine.succeed("systemctl show test-timer.timer")
          assert_contains(out, "OnCalendar=Fri 2012-11-23 16:00:00")

      with subtest("targets"):
          # Modifying some special targets like hybrid-sleep.target does nothing
          out = switch_to_specialisation("${machine}", "hybridSleepModified")
          assert_contains(out, "stopping the following units: test-timer.timer\n")
          assert_lacks(out, "NOT restarting the following changed units:")
          assert_lacks(out, "reloading the following units:")
          assert_lacks(out, "\nrestarting the following units:")
          assert_lacks(out, "\nstarting the following units:")
          assert_lacks(out, "the following new units were started:")

          # Adding a new target starts it
          out = switch_to_specialisation("${machine}", "target")
          assert_lacks(out, "stopping the following units:")
          assert_lacks(out, "NOT restarting the following changed units:")
          assert_lacks(out, "reloading the following units:")
          assert_lacks(out, "\nrestarting the following units:")
          assert_lacks(out, "\nstarting the following units:")
          assert_contains(out, "the following new units were started: test-target.target\n")

          # Changing a target doesn't print anything because the unit is filtered
          machine.systemctl("start test-service.service")
          out = switch_to_specialisation("${machine}", "targetModified")
          assert_lacks(out, "stopping the following units:")
          assert_lacks(out, "NOT restarting the following changed units:")
          assert_lacks(out, "reloading the following units:")
          assert_lacks(out, "\nrestarting the following units:")
          assert_lacks(out, "\nstarting the following units:")
          assert_lacks(out, "the following new units were started:")
          machine.succeed("systemctl is-active test-service.service")  # target was not restarted

          # With X-StopOnReconfiguration, the target gets stopped and started
          out = switch_to_specialisation("${machine}", "targetModifiedStopOnReconfig")
          assert_lacks(out, "stopping the following units:")
          assert_lacks(out, "NOT restarting the following changed units:")
          assert_lacks(out, "reloading the following units:")
          assert_lacks(out, "\nrestarting the following units:")
          assert_lacks(out, "\nstarting the following units:")
          assert_lacks(out, "the following new units were started:")
          machine.fail("systemctl is-active test-service.service")  # target was restarted

          # Remove the target by switching to the old specialisation
          out = switch_to_specialisation("${machine}", "timerModified")
          assert_contains(out, "stopping the following units: test-target.target\n")
          assert_lacks(out, "NOT restarting the following changed units:")
          assert_lacks(out, "reloading the following units:")
          assert_lacks(out, "\nrestarting the following units:")
          assert_lacks(out, "\nstarting the following units:")
          assert_contains(out, "the following new units were started: test-timer.timer\n")

      with subtest("paths"):
          out = switch_to_specialisation("${machine}", "path")
          assert_contains(out, "stopping the following units: test-timer.timer\n")
          assert_lacks(out, "NOT restarting the following changed units:")
          assert_lacks(out, "reloading the following units:")
          assert_lacks(out, "\nrestarting the following units:")
          assert_lacks(out, "\nstarting the following units:")
          assert_contains(out, "the following new units were started: test-watch.path\n")
          machine.fail("test -f /testpath-modified")

          # touch the file, unit should be triggered
          machine.succeed("touch /testpath")
          machine.wait_until_succeeds("test -f /testpath-modified")
          machine.succeed("rm /testpath /testpath-modified")
          machine.systemctl("stop test-watch.service")
          switch_to_specialisation("${machine}", "pathModified")
          machine.succeed("touch /testpath")
          machine.fail("test -f /testpath-modified")
          machine.succeed("touch /testpath2")
          machine.wait_until_succeeds("test -f /testpath-modified")

      # This test ensures that changes to slice configuration get applied.
      # We test this by having a slice that allows no memory allocation at
      # all and starting a service within it. If the service crashes, the slice
      # is applied and if we modify the slice to allow memory allocation, the
      # service should successfully start.
      with subtest("slices"):
          machine.succeed("echo 0 > /proc/sys/vm/panic_on_oom")  # allow OOMing
          out = switch_to_specialisation("${machine}", "slice")
          # assert_lacks(out, "stopping the following units:") not relevant
          assert_lacks(out, "NOT restarting the following changed units:")
          assert_lacks(out, "reloading the following units:")
          assert_lacks(out, "\nrestarting the following units:")
          assert_lacks(out, "\nstarting the following units:")
          assert_lacks(out, "the following new units were started:")
          machine.fail("systemctl start testservice.service")

          out = switch_to_specialisation("${machine}", "sliceModified")
          assert_lacks(out, "stopping the following units:")
          assert_lacks(out, "NOT restarting the following changed units:")
          assert_lacks(out, "reloading the following units:")
          assert_lacks(out, "\nrestarting the following units:")
          assert_lacks(out, "\nstarting the following units:")
          assert_lacks(out, "the following new units were started:")
          machine.succeed("systemctl start testservice.service")
          machine.succeed("echo 1 > /proc/sys/vm/panic_on_oom")  # disallow OOMing

      with subtest("dbus reloads"):
          out = switch_to_specialisation("${machine}", "")
          out = switch_to_specialisation("${machine}", "dbusReload")
          assert_lacks(out, "stopping the following units:")
          assert_lacks(out, "NOT restarting the following changed units:")
          assert_contains(out, "reloading the following units: ${dbusService}\n")
          assert_lacks(out, "\nrestarting the following units:")
          assert_lacks(out, "\nstarting the following units:")
          assert_lacks(out, "the following new units were started:")

      with subtest("generators"):
          out = switch_to_specialisation("${machine}", "generators")
          # The service is not started by anything, so we start it manually
          machine.succeed("systemctl start simple-generated.service && systemctl is-active simple-generated.service")
          out = switch_to_specialisation("${machine}", "")
          # Assert switching to a different generation doesn't touch units created by generators
          machine.succeed("systemctl is-active simple-generated.service")

    ''
    + scriptForPart "user" ''
      switch_to_specialisation("${machine}", "")

      with subtest("user services"):
          machine.wait_for_unit("user@1001.service")
          user_env = "XDG_RUNTIME_DIR=/run/user/1001"

          def user_systemctl(args):
              return machine.succeed(f"sudo -u usertest {user_env} systemctl --user {args}")

          # Add a user service — starting default.target should pull it in via
          # the WantedBy dependency.
          out = switch_to_specialisation("${machine}", "simpleUserService")
          user_systemctl("is-active usertest.service")

          # No-op switch leaves the test unit alone.
          out = switch_to_specialisation("${machine}", "simpleUserService")
          assert_lacks(out, "usertest.service")
          assert_contains(out, "restarting the following user units: nixos-activation.service")

          # Modifying the unit stop-starts it (default stopIfChanged=true)
          out = switch_to_specialisation("${machine}", "simpleUserServiceModified")
          assert_contains(out, "stopping the following user units: usertest.service")
          assert_contains(out, "starting the following user units: usertest.service")
          user_systemctl("is-active usertest.service")

          # stopIfChanged=false restarts instead
          out = switch_to_specialisation("${machine}", "simpleUserServiceNostop")
          assert_lacks(out, "stopping the following user units:")
          assert_contains(out, "restarting the following user units: usertest.service")
          user_systemctl("is-active usertest.service")

          # reloadIfChanged=true reloads instead
          out = switch_to_specialisation("${machine}", "simpleUserServiceReload")
          assert_lacks(out, "stopping the following user units:")
          assert_lacks(out, "restarting the following user units: usertest.service")
          assert_contains(out, "reloading the following user units: usertest.service")
          user_systemctl("is-active usertest.service")

          # reloadTriggers change triggers a reload
          switch_to_specialisation("${machine}", "simpleUserService")
          user_systemctl("is-active usertest.service")
          out = switch_to_specialisation("${machine}", "simpleUserServiceReloadTrigger")
          assert_contains(out, "reloading the following user units: usertest.service")
          user_systemctl("is-active usertest.service")

          # A failing user unit propagates a non-zero exit to the parent so
          # the overall switch reports failure.
          out = switch_to_specialisation("${machine}", "simpleUserServiceFailing", fail=True)
          assert_contains(out, "stopping the following user units: usertest.service")
          assert_contains(out, "Failed to start user unit usertest.service")
          assert_contains(out, "warning: the following user units failed: usertest.service")
          assert_contains(out, "warning: user activation for usertest failed")
          # Recover for the removal assertion below.
          switch_to_specialisation("${machine}", "simpleUserService")
          user_systemctl("is-active usertest.service")

          # Removing the unit stops it
          out = switch_to_specialisation("${machine}", "")
          assert_contains(out, "stopping the following user units: usertest.service")
          machine.fail(f"sudo -u usertest {user_env} systemctl --user is-active usertest.service")

          # Migration from a home-directory manager to NixOS: pre-seed a unit
          # in ~/.config/systemd/user and start it, then switch to a config
          # that defines the same unit in /etc/systemd/user and whose user
          # activation removes the ~/.config copy (mimicking sd-switch).
          def seed_home_unit():
              machine.succeed(
                  "sudo -u usertest mkdir -p ~usertest/.config/systemd/user/default.target.wants",
                  "sudo -u usertest cp ${homeMigratedUnit} ~usertest/.config/systemd/user/migrated.service",
                  "sudo -u usertest ln -sfn ../migrated.service ~usertest/.config/systemd/user/default.target.wants/migrated.service",
              )
              user_systemctl("daemon-reload")
              user_systemctl("start migrated.service")
              user_systemctl("is-active migrated.service")
              out = machine.succeed(f"sudo -u usertest {user_env} cat /run/user/1001/migrated-owner")
              assert_contains(out, "home")
              out = user_systemctl("show -p FragmentPath migrated.service")
              assert_contains(out, "/.config/systemd/user/migrated.service")

          seed_home_unit()
          out = switch_to_specialisation("${machine}", "userServiceMigratedToNixos")
          # Pass 1 must not touch it (still owned by ~/.config at that point)
          assert_lacks(out, "stopping the following user units: migrated.service")
          # Pass 2 starts the now-unmasked /etc copy after sd-switch stopped it
          assert_contains(out, "starting (post-activation) the following user units: migrated.service")
          user_systemctl("is-active migrated.service")
          out = user_systemctl("show -p FragmentPath migrated.service")
          assert_contains(out, "/etc/systemd/user/migrated.service")
          out = machine.succeed(f"sudo -u usertest {user_env} cat /run/user/1001/migrated-owner")
          assert_contains(out, "nixos")

          # Reset and test the variant where the previous manager leaves the
          # unit running: pass 2 must restart it.
          switch_to_specialisation("${machine}", "")
          machine.fail(f"sudo -u usertest {user_env} systemctl --user is-active migrated.service")
          seed_home_unit()
          out = switch_to_specialisation("${machine}", "userServiceMigratedToNixosNoStop")
          assert_contains(out, "restarting (post-activation) the following user units: migrated.service")
          user_systemctl("is-active migrated.service")
          out = user_systemctl("show -p FragmentPath migrated.service")
          assert_contains(out, "/etc/systemd/user/migrated.service")
          out = machine.succeed(f"sudo -u usertest {user_env} cat /run/user/1001/migrated-owner")
          assert_contains(out, "nixos")

          # Pass 2 must honour reloadIfChanged.
          switch_to_specialisation("${machine}", "")
          machine.fail(f"sudo -u usertest {user_env} systemctl --user is-active migrated.service")
          seed_home_unit()
          out = switch_to_specialisation("${machine}", "userServiceMigratedToNixosReloadOnly")
          assert_lacks(out, "restarting (post-activation) the following user units: migrated.service")
          assert_contains(out, "reloading (post-activation) the following user units: migrated.service")
          user_systemctl("is-active migrated.service")
          # Reloaded only, so the home ExecStart never re-ran.
          out = machine.succeed(f"sudo -u usertest {user_env} cat /run/user/1001/migrated-owner")
          assert_contains(out, "home")

          # Pass 2 must honour restartIfChanged = false.
          switch_to_specialisation("${machine}", "")
          machine.fail(f"sudo -u usertest {user_env} systemctl --user is-active migrated.service")
          seed_home_unit()
          out = switch_to_specialisation("${machine}", "userServiceMigratedToNixosNoRestart")
          assert_lacks(out, "\nrestarting (post-activation) the following user units: migrated.service")
          assert_contains(out, "NOT restarting (post-activation) the following user units: migrated.service")
          user_systemctl("is-active migrated.service")
          out = machine.succeed(f"sudo -u usertest {user_env} cat /run/user/1001/migrated-owner")
          assert_contains(out, "home")

          # Migration from a lower-priority search-path entry ($XDG_DATA_HOME
          # here, standing in for ~/.nix-profile/share etc.). /etc outranks
          # these, so pass 2 must restart onto the /etc definition.
          switch_to_specialisation("${machine}", "")
          machine.fail(f"sudo -u usertest {user_env} systemctl --user is-active migrated.service")
          machine.succeed(
              "sudo -u usertest mkdir -p ~usertest/.local/share/systemd/user",
              "sudo -u usertest cp ${dataMigratedUnit} ~usertest/.local/share/systemd/user/migrated.service",
          )
          user_systemctl("daemon-reload")
          user_systemctl("start migrated.service")
          user_systemctl("is-active migrated.service")
          out = machine.succeed(f"sudo -u usertest {user_env} cat /run/user/1001/migrated-owner")
          assert_contains(out, "data")
          out = user_systemctl("show -p FragmentPath migrated.service")
          assert_contains(out, "/.local/share/systemd/user/migrated.service")
          out = switch_to_specialisation("${machine}", "userServiceMigratedShadowed")
          assert_contains(out, "restarting (post-activation) the following user units: migrated.service")
          user_systemctl("is-active migrated.service")
          out = user_systemctl("show -p FragmentPath migrated.service")
          assert_contains(out, "/etc/systemd/user/migrated.service")
          out = machine.succeed(f"sudo -u usertest {user_env} cat /run/user/1001/migrated-owner")
          assert_contains(out, "nixos")
          # Switching again must NOT touch it: /etc already had it, so it is
          # not a candidate even though the lower-priority copy is still there.
          out = switch_to_specialisation("${machine}", "userServiceMigratedShadowed")
          assert_lacks(out, "migrated.service")
          machine.succeed("sudo -u usertest rm -rf ~usertest/.local/share/systemd")
          user_systemctl("daemon-reload")

          # Units that remain shadowed by ~/.config must be left alone in both
          # passes even though /etc now also defines them.
          switch_to_specialisation("${machine}", "")
          seed_home_unit()
          out = switch_to_specialisation("${machine}", "userServiceMigratedShadowed")
          assert_lacks(out, "migrated.service")
          out = user_systemctl("show -p FragmentPath migrated.service")
          assert_contains(out, "/.config/systemd/user/migrated.service")
          out = machine.succeed(f"sudo -u usertest {user_env} cat /run/user/1001/migrated-owner")
          assert_contains(out, "home")
          # Clean up
          machine.succeed("sudo -u usertest rm -rf ~usertest/.config/systemd")
          user_systemctl("daemon-reload")
          user_systemctl("stop migrated.service")
          switch_to_specialisation("${machine}", "")

      with subtest("user unit loaded from outside /etc/systemd/user"):
          switch_to_specialisation("${machine}", "linkedUserUnit")
          user_systemctl("start linked.service")

          assert_contains(
              user_systemctl("show -p FragmentPath linked.service"),
              "FragmentPath=/etc/profiles/per-user/usertest/share/systemd/user/linked.service",
          )

          out = switch_to_specialisation("${machine}", "linkedUserUnitModified")
          assert_contains(out, "stopping the following user units: linked.service")
          assert_contains(out, "starting the following user units: linked.service")

          out = switch_to_specialisation("${machine}", "")
          assert_contains(out, "stopping the following user units: linked.service")
          machine.fail(f"sudo -u usertest {user_env} systemctl --user is-active linked.service")

      def assert_symlinked_unit(fragment_dir, version):
          user_systemctl("is-active symlinked.service")
          assert_contains(
              user_systemctl("show -p FragmentPath symlinked.service"),
              f"{fragment_dir}/symlinked.service",
          )
          running = machine.succeed("cat /run/user/1001/symlinked-version").strip()
          assert running == version, f"expected {version}, got {running}"

      def start_from_home_symlink():
          machine.succeed(
              "sudo -u usertest mkdir -p ~usertest/.config/systemd/user",
              "sudo -u usertest ln -sfn ${symlinkedUserUnitPackage "v1"}/lib/systemd/user/symlinked.service ~usertest/.config/systemd/user/symlinked.service",
          )
          user_systemctl("daemon-reload")
          user_systemctl("restart symlinked.service")
          assert_symlinked_unit("/.config/systemd/user", "v1")

      with subtest("user activation removes a home symlink to the same package file"):
          switch_to_specialisation("${machine}", "symlinkedUserUnit")
          start_from_home_symlink()
          machine.succeed("sudo -u usertest touch ~usertest/drop-home-unit")
          out = switch_to_specialisation("${machine}", "symlinkedUserUnitBumped")
          assert_lacks(out, "stopping the following user units: symlinked.service")
          assert_contains(out, "restarting (post-activation) the following user units: symlinked.service")
          assert_symlinked_unit("/etc/systemd/user", "v2")

      with subtest("user unit shadowed by a home symlink to the same package file is left alone"):
          switch_to_specialisation("${machine}", "symlinkedUserUnit")
          start_from_home_symlink()
          for specialisation in ["", "symlinkedUserUnit", "symlinkedUserUnitBumped"]:
              out = switch_to_specialisation("${machine}", specialisation)
              assert_lacks(out, "symlinked.service")
              assert_symlinked_unit("/.config/systemd/user", "v1")

          machine.succeed("sudo -u usertest rm -rf ~usertest/.config/systemd")
          user_systemctl("daemon-reload")
          user_systemctl("stop symlinked.service")
          switch_to_specialisation("${machine}", "")
    '';
}
