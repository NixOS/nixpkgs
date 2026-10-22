{ pkgs, package, ... }:
let
  rpcSecret = "supersecret";
  rpc-listen-port = 6800;
  curlBody = {
    jsonrpc = 2.0;
    id = 1;
    method = "aria2.getVersion";
    params = [ "token:${rpcSecret}" ];
  };
  addUriBody = {
    jsonrpc = 2.0;
    id = 2;
    method = "aria2.addUri";
    params = [
      "token:${rpcSecret}"
      [ "http://localhost/index.html" ]
      {
        dir = "/tmp";
        out = "aria2-test";
      }
    ];
  };
  globalStatBody = {
    jsonrpc = 2.0;
    id = 3;
    method = "aria2.getGlobalStat";
    params = [ "token:${rpcSecret}" ];
  };
  xmlBody = pkgs.writeText "aria2-get-version.xml" ''
    <?xml version="1.0"?>
    <methodCall>
      <methodName>aria2.getVersion</methodName>
      <params>
        <param><value><string>token:${rpcSecret}</string></value></param>
      </params>
    </methodCall>
  '';
  documentRoot = pkgs.writeTextDir "index.html" "aria2 test payload\n";
in
{
  name = package.pname;

  nodes.machine = {
    environment.etc."aria2Rpc".text = rpcSecret;
    services.aria2 = {
      enable = true;
      inherit package;
      rpcSecretFile = "/etc/aria2Rpc";
      settings = {
        inherit rpc-listen-port;
        allow-overwrite = false;
        check-integrity = true;
        console-log-level = "warn";
        listen-port = [
          {
            from = 20000;
            to = 20010;
          }
          {
            from = 22222;
            to = 22222;
          }
        ];
        max-concurrent-downloads = 50;
        seed-ratio = 1.2;
        summary-interval = 0;
      };
    };
    services.nginx = {
      enable = true;
      virtualHosts."localhost".root = documentRoot;
    };
  };

  testScript = ''
    machine.start()
    machine.wait_for_unit("aria2.service")
    curl_cmd = 'curl --fail-with-body -X POST -H "Content-Type: application/json" \
                -d \'${builtins.toJSON curlBody}\' http://localhost:${toString rpc-listen-port}/jsonrpc'
    print(machine.wait_until_succeeds(curl_cmd, timeout=10))

    machine.wait_for_unit("nginx.service")

    xml_cmd = 'curl --fail-with-body -X POST -H "Content-Type: text/xml" \
               --data-binary @${xmlBody} http://localhost:${toString rpc-listen-port}/rpc'
    print(machine.succeed(xml_cmd))

    add_cmd = 'curl --fail-with-body -X POST -H "Content-Type: application/json" \
               -d \'${builtins.toJSON addUriBody}\' http://localhost:${toString rpc-listen-port}/jsonrpc'
    print(machine.succeed(add_cmd))
    machine.wait_until_succeeds("cmp ${documentRoot}/index.html /tmp/aria2-test", timeout=30)

    stat_cmd = 'curl --fail-with-body -X POST -H "Content-Type: application/json" \
                -d \'${builtins.toJSON globalStatBody}\' http://localhost:${toString rpc-listen-port}/jsonrpc'
    print(machine.succeed(stat_cmd))

    machine.succeed("systemctl stop aria2.service")
    machine.wait_until_fails("systemctl is-active aria2.service", timeout=10)

    machine.shutdown()
  '';

  meta.maintainers = with pkgs.lib.maintainers; [
    timhae
    ProxyVT
  ];
}
