{ pkgs, ... }:
let
  # Test values, only used inside the VM.
  adminToken = "garage-ui-test-admin-token";
  rpcSecret = "5c1915fa04d0b6739675c61bf5907eb0fe3d9c69850c83820f51b4d25d13868c";

  uiConfig = (pkgs.formats.yaml { }).generate "garage-ui.yaml" {
    server = {
      host = "127.0.0.1";
      port = 8080;
    };
    garage = {
      endpoint = "http://127.0.0.1:3900";
      admin_endpoint = "http://127.0.0.1:3903";
      admin_token = adminToken;
      region = "garage";
    };
    auth.token.enabled = true;
  };
in
{
  name = "garage-ui";
  meta.maintainers = with pkgs.lib.maintainers; [ tioan ];

  nodes.machine =
    { pkgs, lib, ... }:
    {
      services.garage = {
        enable = true;
        package = pkgs.garage_2;
        settings = {
          replication_factor = 1;
          rpc_bind_addr = "127.0.0.1:3901";
          rpc_public_addr = "127.0.0.1:3901";
          rpc_secret = rpcSecret;
          s3_api = {
            s3_region = "garage";
            api_bind_addr = "127.0.0.1:3900";
          };
          admin = {
            api_bind_addr = "127.0.0.1:3903";
            admin_token = adminToken;
          };
        };
      };

      systemd.services.garage-ui = {
        wantedBy = [ "multi-user.target" ];
        after = [ "garage.service" ];
        serviceConfig = {
          ExecStart = "${lib.getExe pkgs.garage-ui} --config ${uiConfig}";
          DynamicUser = true;
          # garage-ui refuses to start until Garage's admin API answers.
          Restart = "on-failure";
          RestartSec = 1;
        };
      };

      environment.systemPackages = [ pkgs.jq ];

      # Garage requires at least 1GiB of free disk space to run.
      virtualisation.diskSize = 2 * 1024;
    };

  testScript = ''
    import json

    machine.wait_for_unit("garage.service")
    machine.wait_for_open_port(3903)

    with subtest("create a layout, a bucket and a key"):
        node_id = machine.succeed("garage node id").split("@")[0]
        machine.succeed(f"garage layout assign -z test -c 1G {node_id}")
        machine.succeed("garage layout apply --version 1")
        machine.succeed("garage bucket create test-bucket")
        machine.succeed("garage key create test-key")
        machine.succeed("garage bucket allow --read --write --owner test-bucket --key test-key")

    machine.wait_for_unit("garage-ui.service")
    machine.wait_for_open_port(8080)
    base = "http://127.0.0.1:8080"

    with subtest("health check and frontend"):
        machine.succeed(f"curl -fsS {base}/api/v1/health")
        index = machine.succeed(f"curl -fsS {base}/")
        assert '<div id="root">' in index, index

    with subtest("the API requires a login"):
        status = machine.succeed(f"curl -sS -o /dev/null -w '%{{http_code}}' {base}/api/v1/buckets")
        assert status == "401", status

    token = machine.succeed(
        f"curl -fsS --json '{json.dumps({'token': '${adminToken}'})}' {base}/auth/login-token | jq -er .token"
    ).strip()
    curl = f"curl -fsS -H 'Authorization: Bearer {token}'"

    with subtest("list the bucket and read its details"):
        buckets = json.loads(machine.succeed(f"{curl} {base}/api/v1/buckets"))
        names = [b["name"] for b in buckets["data"]["buckets"]]
        assert names == ["test-bucket"], buckets
        machine.succeed(f"{curl} {base}/api/v1/buckets/test-bucket")

    with subtest("upload and download an object"):
        machine.succeed("echo hello > /tmp/hello.txt")
        machine.succeed(f"{curl} -F file=@/tmp/hello.txt {base}/api/v1/buckets/test-bucket/objects")
        content = machine.succeed(f"{curl} {base}/api/v1/buckets/test-bucket/objects/hello.txt")
        assert content == "hello\n", content
  '';
}
