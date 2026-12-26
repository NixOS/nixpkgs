{ ... }:

# Try `systemd.stateMigrations` on fake applications with just a data file

let
  stateDir = "/var/lib/fakeapp";
  events = "${stateDir}/events";
  dataFile = "${stateDir}/data";
  stamp = "${stateDir}/.nixos-state-migration";

  record = tag: "echo ${tag} >> ${events}";

  # for nodes guarded by a `backup`
  guardedDir = "/var/lib/guarded";
  guardedEvents = "${guardedDir}/events";
  guardedData = "${guardedDir}/data";
  guardedStamp = "${guardedDir}/.nixos-state-migration";
  guardedBackups = "/var/lib/guarded-backups";
  guardedRecord = tag: "echo ${tag} >> ${guardedEvents}";
  retry = {
    Restart = "on-failure";
    RestartMode = "direct";
    RestartSec = "1s";
  };
in
{
  name = "state-migrations";

  nodes.machine =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      version = config.systemd.stateMigrations.fakeapp.version;
    in
    {
      systemd.tmpfiles.rules = [ "d ${stateDir} 0755 root root - -" ];

      systemd.services.fakeapp = {
        description = "Fake application ${version}";
        wantedBy = [ "multi-user.target" ];
        serviceConfig = {
          Type = "notify";
          NotifyAccess = "all";
          ExecStart = pkgs.writeShellScript "fakeapp-${version}" ''
            ${record "app-start-${version}"}
            ${config.systemd.package}/bin/systemd-notify --ready
            exec sleep infinity
          '';
        };
      };

      systemd.stateMigrations.disabled = {
        version = "1.0.0";
        stateFile = "/var/lib/disabled/.nixos-state-migration";
      };

      systemd.stateMigrations.fakeapp = {
        enable = true;
        version = lib.mkDefault "1.0.0";
        stateFile = stamp;
        before = [ "fakeapp.service" ];
        backupDir = "${stateDir}/backup";

        freshInstallTest = "test ! -e ${dataFile}";
        onFreshInstall = ''
          ${record "fresh"}
          echo seeded > ${dataFile}
        '';
        backup = "cp ${dataFile} $BACKUP/data";
        onUpgrade = lib.mkDefault (record "on-upgrade");
      };

      specialisation = {
        v2.configuration.systemd.stateMigrations.fakeapp.version = "2.0.0";
        v3.configuration.systemd.stateMigrations.fakeapp.version = "3.0.0";

        # failing upgrade
        failing.configuration.systemd.stateMigrations.fakeapp = {
          version = "4.0.0";
          onUpgrade = ''
            ${record "on-upgrade-fail"}
            exit 7
          '';
        };

        # 3.0.0 -> 9.0.0 skips major releases
        skipping.configuration.systemd.stateMigrations.fakeapp = {
          version = "9.0.0";
          maxSkip = "major";
        };

        # control for `skipping`: the same jump without skip limit
        bigJump.configuration.systemd.stateMigrations.fakeapp.version = "9.0.0";

        # an upgrade that fails on first try, like before a credential is there
        flaky.configuration = {
          systemd.stateMigrations.fakeapp = {
            version = "10.0.0";
            onUpgrade = ''
              if [ ! -e ${stateDir}/flaked ]; then
                touch ${stateDir}/flaked
                ${record "flake"}
                exit 1
              fi
              ${record "on-upgrade"}
            '';
            serviceConfig = retry;
          };
          systemd.services.fakeapp-migrate-pre.unitConfig.StartLimitIntervalSec = 0;
        };

        # downgrade with retry
        flakyDowngrade.configuration = {
          systemd.stateMigrations.fakeapp = {
            version = "9.0.0";
            serviceConfig = retry;
          };
          systemd.services.fakeapp-migrate-pre.unitConfig.StartLimitIntervalSec = 0;
        };
      };
    };

  nodes.guarded =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      version = config.systemd.stateMigrations.guarded.version;
    in
    {
      users.users.guarded = {
        isSystemUser = true;
        group = "guarded";
      };
      users.groups.guarded = { };

      systemd.tmpfiles.rules = [
        "d ${guardedDir} 0755 guarded guarded - -"
        "f ${guardedEvents} 0666 guarded guarded - -"
        "d ${guardedBackups} 0700 guarded guarded - -"
      ];

      systemd.services.guarded = {
        description = "Guarded application ${version}";
        wantedBy = [ "multi-user.target" ];
        serviceConfig = {
          Type = "notify";
          NotifyAccess = "all";
          ExecStart = pkgs.writeShellScript "guarded-${version}" ''
            ${guardedRecord "app-start-${version}"}
            ${config.systemd.package}/bin/systemd-notify --ready
            exec sleep infinity
          '';
        };
      };

      systemd.stateMigrations.guarded = {
        enable = true;
        version = lib.mkDefault "1.0.0";
        stateFile = guardedStamp;
        before = [ "guarded.service" ];
        backupDir = guardedBackups;
        serviceConfig.User = "guarded";

        freshInstallTest = "test ! -e ${guardedData}";
        installedVersion = "cat ${guardedData}";
        onFreshInstall = ''
          ${guardedRecord "fresh"}
          echo 1.0.0 > ${guardedData}
        '';
        backup = ''
          ${guardedRecord "backup"}
          cp ${guardedData} "$BACKUP/data"
        '';
        onUpgrade = lib.mkDefault ''
          ${guardedRecord "on-upgrade-$MIGRATION_FROM"}
          echo ${version} > ${guardedData}
        '';
      };

      specialisation = {
        v1.configuration.systemd.stateMigrations.guarded.version = "1.0.0";
        v2.configuration.systemd.stateMigrations.guarded.version = "2.0.0";
        v4.configuration.systemd.stateMigrations.guarded.version = "4.0.0";

        # an upgrade with retry, fails the first time
        flaky.configuration = {
          systemd.stateMigrations.guarded = {
            version = "3.0.0";
            onUpgrade = ''
              if [ ! -e ${guardedDir}/flaked ]; then
                touch ${guardedDir}/flaked
                ${guardedRecord "flake"}
                exit 1
              fi
              ${guardedRecord "on-upgrade-$MIGRATION_FROM"}
              echo 3.0.0 > ${guardedData}
            '';
            serviceConfig = retry;
          };
          systemd.services.guarded-migrate-pre.unitConfig.StartLimitIntervalSec = 0;
        };
      };
    };

  testScript =
    # python
    ''
      PRE = "fakeapp-migrate-pre.service"


      def switch(name: str, node=machine) -> int:
          status, out = node.execute(
              f"/run/booted-system/specialisation/{name}/bin/switch-to-configuration switch"
          )
          print(out)
          return status


      def restart_all() -> None:
          machine.succeed(f"systemctl restart {PRE} fakeapp.service")


      def events() -> list[str]:
          return machine.succeed("cat ${events}").split()


      def stamp() -> dict[str, str]:
          out = machine.succeed("cat ${stamp}").strip()
          return dict(line.split("=", 1) for line in out.splitlines())


      def exit_status(unit: str, node=machine) -> int:
          return int(node.succeed(f"systemctl show -p ExecMainStatus --value {unit}").strip())


      def n_restarts(unit: str, node=machine) -> int:
          return int(node.succeed(f"systemctl show -p NRestarts --value {unit}").strip())


      def unit_log(unit: str, node=machine) -> str:
          # one journal holds every test phase, so grep would find earlier runs
          invocation = node.succeed(f"systemctl show -p InvocationID --value {unit}").strip()
          assert invocation, f"{unit} has no InvocationID"
          return node.succeed(f"journalctl --no-pager _SYSTEMD_INVOCATION_ID={invocation}")


      machine.wait_for_unit("multi-user.target")
      machine.wait_for_unit("fakeapp.service")

      with subtest("an entry that is not enabled makes no units"):
          machine.fail("systemctl cat disabled-migrate-pre.service")
          machine.fail("systemctl cat disabled-migrate.target")

      with subtest("fresh installation"):
          t.assertEqual(events(), ["fresh", "app-start-1.0.0"])
          t.assertEqual(stamp(), {"version": "1.0.0", "phase": "complete"})
          t.assertEqual(machine.succeed("cat ${dataFile}").strip(), "seeded")

      with subtest("unchanged version is a no-op"):
          before = events()
          restart_all()
          t.assertIn("state is already at version 1.0.0", unit_log(PRE))
          # Only the application restart the transaction asked for.
          t.assertEqual(events()[len(before) :], ["app-start-1.0.0"])

      with subtest("an upgrade runs its hook before the restart"):
          before = events()
          t.assertEqual(switch("v2"), 0)
          t.assertEqual(
              events()[len(before) :],
              ["on-upgrade", "app-start-2.0.0"],
          )
          t.assertEqual(stamp(), {"version": "2.0.0", "phase": "complete", "previous": "1.0.0"})

      with subtest("backup was taken"):
          t.assertEqual(machine.succeed("cat ${stateDir}/backup/upgrade-2.0.0/data").strip(), "seeded")

      with subtest("re-running the migration changes nothing"):
          before = events()
          restart_all()
          t.assertEqual(events()[len(before) :], ["app-start-2.0.0"])
          t.assertEqual(stamp(), {"version": "2.0.0", "phase": "complete", "previous": "1.0.0"})

      with subtest("the next upgrade runs its hook again"):
          before = events()
          t.assertEqual(switch("v3"), 0)
          t.assertEqual(
              events()[len(before) :],
              ["on-upgrade", "app-start-3.0.0"],
          )
          t.assertEqual(stamp(), {"version": "3.0.0", "phase": "complete", "previous": "2.0.0"})

      with subtest("a failing upgrade stops the app"):
          before = events()
          t.assertNotEqual(switch("failing"), 0)
          t.assertEqual(events()[len(before) :], ["on-upgrade-fail"])
          machine.succeed(f"systemctl is-failed {PRE}")
          machine.fail("systemctl is-active fakeapp.service")
          t.assertEqual(stamp(), {"version": "3.0.0", "phase": "complete", "previous": "2.0.0"})
          # Not the refusal status, so `Restart=on-failure` still retries it.
          t.assertEqual(exit_status(PRE), 7)

      with subtest("recovering by redeploying the version that is on disk"):
          before = events()
          t.assertEqual(switch("v3"), 0)
          t.assertEqual(events()[len(before) :], ["app-start-3.0.0"])

      with subtest("downgrade is refused"):
          before = events()
          t.assertNotEqual(switch("v2"), 0)
          machine.succeed(f"systemctl is-failed {PRE}")
          machine.fail("systemctl is-active fakeapp.service")
          t.assertIn("refusing to move from version 3.0.0 back to 2.0.0", unit_log(PRE))
          # The refusal status, which `RestartPreventExitStatus` keeps from a retry.
          t.assertEqual(exit_status(PRE), 78)
          t.assertEqual(events()[len(before) :], [])
          t.assertEqual(stamp(), {"version": "3.0.0", "phase": "complete", "previous": "2.0.0"})

      with subtest("skipping a release series is refused"):
          before = events()
          t.assertNotEqual(switch("skipping"), 0)
          machine.succeed(f"systemctl is-failed {PRE}")
          t.assertIn("at least one major release series is skipped", unit_log(PRE))
          t.assertEqual(exit_status(PRE), 78)
          t.assertEqual(events()[len(before) :], [])
          t.assertEqual(stamp(), {"version": "3.0.0", "phase": "complete", "previous": "2.0.0"})

      with subtest("control: the same jump is allowed without a skip limit"):
          before = events()
          t.assertEqual(switch("bigJump"), 0)
          t.assertEqual(
              events()[len(before) :],
              ["on-upgrade", "app-start-9.0.0"],
          )
          t.assertEqual(stamp(), {"version": "9.0.0", "phase": "complete", "previous": "3.0.0"})

      with subtest("an existing installation without a stamp is backfilled, not reinitialised"):
          before = events()
          machine.succeed("rm ${stamp}")
          restart_all()
          t.assertEqual(events()[len(before) :], ["app-start-9.0.0"])
          t.assertEqual(stamp(), {"version": "9.0.0", "phase": "complete"})
          t.assertIn("without a recorded version", unit_log(PRE))

      with subtest("control: without data it is treated as a fresh installation"):
          before = events()
          machine.succeed("rm ${stamp} ${dataFile}")
          restart_all()
          t.assertEqual(events()[len(before) :], ["fresh", "app-start-9.0.0"])
          t.assertEqual(stamp(), {"version": "9.0.0", "phase": "complete"})

      with subtest("a retried failure keeps the start job of the app"):
          before = events()
          t.assertEqual(switch("flaky"), 0)
          t.assertEqual(
              events()[len(before) :],
              ["flake", "on-upgrade", "app-start-10.0.0"],
          )
          t.assertEqual(n_restarts(PRE), 1)
          t.assertEqual(stamp(), {"version": "10.0.0", "phase": "complete", "previous": "9.0.0"})

      with subtest("a refusal is not retried"):
          before = events()
          t.assertNotEqual(switch("flakyDowngrade"), 0)
          t.assertEqual(exit_status(PRE), 78)
          # Past `RestartSec`, so a retry would have shown.
          machine.sleep(3)
          machine.succeed(f"systemctl is-failed {PRE}")
          t.assertEqual(n_restarts(PRE), 0)
          t.assertEqual(events()[len(before) :], [])
          t.assertEqual(switch("flaky"), 0)


      GUARDED_PRE = "guarded-migrate-pre.service"


      def guarded_events() -> list[str]:
          return guarded.succeed("cat ${guardedEvents}").split()


      def guarded_stamp() -> dict[str, str]:
          out = guarded.succeed("cat ${guardedStamp}").strip()
          return dict(line.split("=", 1) for line in out.splitlines())


      guarded.wait_for_unit("guarded.service")

      with subtest("guarded: an upgrade makes a backup"):
          t.assertEqual(guarded_events(), ["fresh", "app-start-1.0.0"])
          before = guarded_events()
          t.assertEqual(switch("v2", guarded), 0)
          t.assertEqual(
              guarded_events()[len(before) :],
              ["backup", "on-upgrade-1.0.0", "app-start-2.0.0"],
          )
          t.assertEqual(guarded_stamp(), {"version": "2.0.0", "phase": "complete", "previous": "1.0.0"})
          t.assertEqual(guarded.succeed("cat ${guardedBackups}/upgrade-2.0.0/data").strip(), "1.0.0")

      with subtest("guarded: a retried failure makes the backup again"):
          before = guarded_events()
          t.assertEqual(switch("flaky", guarded), 0)
          t.assertEqual(
              guarded_events()[len(before) :],
              ["backup", "flake", "backup", "on-upgrade-2.0.0", "app-start-3.0.0"],
          )
          t.assertEqual(n_restarts(GUARDED_PRE, guarded), 1)
          t.assertEqual(guarded_stamp(), {"version": "3.0.0", "phase": "complete", "previous": "2.0.0"})

      with subtest("guarded: an existing installation without a stamp gets a guarded first upgrade"):
          guarded.succeed("rm ${guardedStamp}")
          before = guarded_events()
          t.assertEqual(switch("v4", guarded), 0)
          t.assertIn("found version 3.0.0", unit_log(GUARDED_PRE, guarded))
          t.assertEqual(
              guarded_events()[len(before) :],
              ["backup", "on-upgrade-3.0.0", "app-start-4.0.0"],
          )
          t.assertEqual(guarded_stamp(), {"version": "4.0.0", "phase": "complete", "previous": "3.0.0"})
          t.assertEqual(guarded.succeed("cat ${guardedBackups}/upgrade-4.0.0/data").strip(), "3.0.0")

      with subtest("guarded: a probe that prints nothing refuses"):
          guarded.succeed("rm ${guardedStamp}", ": > ${guardedData}")
          before = guarded_events()
          guarded.fail(f"systemctl restart {GUARDED_PRE} guarded.service")
          t.assertEqual(exit_status(GUARDED_PRE, guarded), 78)
          guarded.fail("systemctl is-active guarded.service")
          guarded.fail("test -e ${guardedStamp}")
          t.assertEqual(guarded_events()[len(before) :], [])

      with subtest("guarded: a probe that finds the deployed version records it"):
          guarded.succeed("echo 4.0.0 > ${guardedData}")
          before = guarded_events()
          guarded.succeed(f"systemctl restart {GUARDED_PRE} guarded.service")
          t.assertEqual(guarded_events()[len(before) :], ["app-start-4.0.0"])
          t.assertEqual(guarded_stamp(), {"version": "4.0.0", "phase": "complete"})
    '';
}
