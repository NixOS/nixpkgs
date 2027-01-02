{ ... }:
{
  name = "nspawn-cgroup";

  containers.machine = { };

  testScript = # python
    ''
      import os
      import signal
      from pathlib import Path

      _, _, rel = Path("/proc/self/cgroup").read_text(encoding="utf-8").partition("0::")
      cgroup = (
          Path("/sys/fs/cgroup")
          / rel.splitlines()[0].removesuffix(" (deleted)").strip().lstrip("/")
          / "nspawn-machine"
      )

      # simulate a stale child cgroup being left behind
      stale = cgroup / "stale"
      stale.mkdir(parents=True)
      assert stale.exists()

      # starting the machine should cleanup any stale children
      machine.start()
      machine.wait_for_unit("default.target")
      assert not stale.exists()

      # check that it's running in the proper cgroup
      assert "populated 1" in (cgroup / "cgroup.events").read_text(encoding="utf-8")

      # kill a process in the container cgroup tree without clean shutdown
      pid = None
      for procs_file in cgroup.rglob("cgroup.procs"):
          for line in procs_file.read_text(encoding="utf-8").splitlines():
              if line.strip():
                  pid = int(line)
                  break
          if pid is not None:
              break

      assert pid is not None, f"expected at least one PID under {cgroup}"
      os.kill(pid, signal.SIGKILL)

      machine.shutdown()
      assert not cgroup.exists()
    '';
}
