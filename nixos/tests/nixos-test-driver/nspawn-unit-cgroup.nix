# Verify containers of a test don't share a unit's cgroup by a sleeper service.
{ lib, ... }:
let
  timeoutStopSec = 30;
  container = {
    systemd.services.sleeper = {
      wantedBy = [ "multi-user.target" ];
      # The process forks, systemd will not get its main PID - like `named`.
      serviceConfig = {
        Type = "forking";
        GuessMainPID = false;
        ExecStart = "/bin/sh -c '/run/current-system/sw/bin/sleep infinity &'";
        TimeoutStopSec = timeoutStopSec;
      };
    };
  };
in
{
  name = "nspawn-unit-cgroup";
  meta.maintainers = [ ];

  containers = lib.genAttrs [ "a" "b" "c" ] (_: container);

  testScript = # python
    ''
      import time

      PROCS = "/sys/fs/cgroup/system.slice/sleeper.service/cgroup.procs"

      def procs(m):
          return m.succeed(f"cat {PROCS}").split()

      start_all()
      for m in (a, b, c):
          m.wait_for_unit("sleeper.service")

      # PIDs from another namespace read as 0
      shared = {m.name: procs(m) for m in (a, b, c)}
      a.log(f"processes in the cgroup of sleeper.service: {shared}")

      t0 = time.monotonic()
      a.succeed("systemctl stop sleeper.service")
      elapsed = time.monotonic() - t0
      a.log(f"stop of sleeper.service took {elapsed:.1f} s (TimeoutStopSec=${toString timeoutStopSec})")

      assert elapsed < ${toString (timeoutStopSec / 3)}, f"stop waited {elapsed:.1f} s for the processes of other containers"
    '';
}
