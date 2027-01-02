{ ... }:

# Module: ../../nixos/modules/services/development/bazel-remote.nix
{
  name = "bazel-remote";

  nodes.machine = { modulesPath, ... }: {
    imports = [ "${modulesPath}/services/development/bazel-remote.nix" ];

    virtualisation.writableStore = true;

    services.bazel-remote = {
      enable = true;

      maxSize = 5;
      httpPort = 8880;
      grpcPort = 9990;
    };
  };

  testScript = ''
    machine.wait_for_unit("bazel-remote.service")
    machine.wait_for_open_port(8880)
    machine.wait_for_open_port(9990)

    # Verify HTTP status endpoint
    status = machine.succeed("curl -s http://localhost:8880/status")
    assert "MaxSize" in status, f"Unexpected status: {status}"

    # Verify cache directory is writable
    machine.succeed("touch /var/cache/bazel-remote/testfile")
  '';
}
