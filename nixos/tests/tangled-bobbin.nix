{ lib, ... }:
{
  name = "tangled-bobbin";
  meta.maintainers = with lib.maintainers; [ esteve ];

  nodes.machine = {
    services.tangled-bobbin = {
      enable = true;
      settings = {
        service_auth.did = "did:web:index.example.com";
        # Neither is reachable in the VM, bobbin has to start regardless
        hydrant.url = "ws://127.0.0.1:13010";
        slingshot.url = "http://127.0.0.1:13011";
      };
    };
  };

  testScript = ''
    machine.wait_for_unit("tangled-bobbin.service")
    machine.wait_for_open_port(8090)
    machine.succeed("curl --fail http://127.0.0.1:8090/.well-known/did.json | grep did:web:index.example.com")
  '';
}
