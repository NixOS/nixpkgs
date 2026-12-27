{ lib, ... }:
let
  wsddHost = hostname: {
    services.samba-wsdd = {
      enable = true;
      openFirewall = true;
      interface = "eth1";
      inherit hostname;
    };
  };

  wsddClient =
    { pkgs, ... }:
    {
      services.wsdd-discovery.enable = true;
      users.users.alice.isNormalUser = true;
      environment.systemPackages = [ pkgs.socat ];
    };
in
{
  name = "wsdd-discovery";
  meta.maintainers = with lib.maintainers; [ ilkecan ];

  nodes = {
    # Up before the clients, so they find it through the reply to their probe.
    early = wsddHost "EARLY-WSDD";
    # Booted after the clients, so they find it through its Hello announcement.
    late = wsddHost "LATE-WSDD";

    client = wsddClient;
    dual = {
      imports = [
        wsddClient
        (wsddHost "DUAL-WSDD")
      ];
    };
  };

  testScript = ''
    list_cmd = "echo list | runuser -u alice -- socat -t 5 - UNIX-CONNECT:/run/wsdd.socket"
    clients = [client, dual]

    early.start()
    early.wait_for_unit("samba-wsdd")

    client.start()
    dual.start()
    dual.wait_for_unit("samba-wsdd")
    for machine in clients:
        machine.wait_for_unit("wsdd-discovery.socket")
        machine.wait_until_succeeds(f"{list_cmd} | grep EARLY-WSDD")
    client.wait_until_succeeds(f"{list_cmd} | grep DUAL-WSDD")

    late.start()
    late.wait_for_unit("samba-wsdd")
    for machine in clients:
        machine.wait_until_succeeds(f"{list_cmd} | grep LATE-WSDD")
  '';
}
