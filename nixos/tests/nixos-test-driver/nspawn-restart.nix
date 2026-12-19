# Check that on restart, commands go to the new container
{ ... }:
{
  name = "nspawn-restart";

  containers.machine = { };

  testScript = # python
    ''
      machine.start()
      machine.wait_for_unit("multi-user.target")
      machine.succeed("touch /run/marker")
      machine.shutdown()

      machine.start()
      machine.wait_for_unit("multi-user.target")
      # the marker is only in the old container
      machine.succeed("test ! -e /run/marker")
    '';
}
