{
  lib,
  ...
}:

let
  certs = import ./common/acme/server/snakeoil-certs.nix;
  domain = certs.domain;
  tlsCert = certs.${domain}.cert;
  tlsKey = certs.${domain}.key;
in
{
  name = "openlist";

  meta.maintainers = with lib.maintainers; [ knightfemale ];

  nodes.machine =
    { pkgs, ... }:
    {
      security.pki.certificateFiles = [ certs.ca.cert ];
      environment.systemPackages = with pkgs; [
        curl
        openlist
        sudo
      ];
      networking.hosts = {
        "::1" = [ domain ];
      };
      systemd.tmpfiles.rules = [
        "d /run/openlist-test-tls 0700 root root -"
        "C /run/openlist-test-tls/cert.pem 0644 root root - ${tlsCert}"
        "C /run/openlist-test-tls/key.pem 0600 root root - ${tlsKey}"
        "d /run/openlist-test-secrets 0700 root root -"
        "f+ /run/openlist-test-secrets/jwt 0400 root root - test-jwt-secret"
      ];
      services.openlist = {
        enable = true;
        mutableConfig = true;
        settings = {
          jwt_secret._secret = "/run/openlist-test-secrets/jwt";
          scheme = {
            # Test CAP_NET_BIND_SERVICE
            https_port = 443;
            http_port = 5244;
            cert_file = "/run/openlist-test-tls/cert.pem";
            key_file = "/run/openlist-test-tls/key.pem";
          };
        };
      };
    };

  testScript = ''
    import json

    machine.wait_for_unit("openlist.service")
    machine.wait_for_open_port(5244)
    machine.wait_for_open_port(443)

    with subtest("Initial setup wizard"):
        result = json.loads(machine.succeed(
            "curl --fail --max-time 10 https://${domain}/api/public/init_status"
        ))
        assert result["data"]["initialized"] is False

        machine.succeed("""
          curl --fail --max-time 10 -X POST --json \
            '{"username": "admin", "password": "initial-password"}' \
            https://${domain}/api/public/init/setup
        """)

        result = json.loads(machine.succeed(
            "curl --fail --max-time 10 https://${domain}/api/public/init_status"
        ))
        assert result["data"]["initialized"] is True

    with subtest("Set admin password"):
        machine.succeed("sudo -u openlist OpenList admin set changed-password --data /var/lib/openlist")

    # Test mutableConfig: runtime values are preserved where the
    # declarative configuration does not override them.
    with subtest("mutableConfig"):
        machine.succeed("systemctl stop openlist")
        machine.succeed("""
            echo '{"site_url": "https://runtime.example", "custom_runtime_key": "preserved"}' > /var/lib/openlist/config.json
        """)
        machine.succeed("systemctl start openlist")
        machine.wait_for_unit("openlist.service")
        result = json.loads(machine.succeed("cat /var/lib/openlist/config.json"))
        # Removed boilerplate option and undeclared runtime key survive the merge
        assert result['site_url'] == "https://runtime.example"
        assert result['custom_runtime_key'] == "preserved"
        # Declarative values take precedence
        assert result['scheme']['https_port'] == 443
        # Secrets are loaded from systemd credentials
        assert result['jwt_secret'] == "test-jwt-secret"
        machine.wait_for_open_port(5244)
        machine.wait_for_open_port(443)

    with subtest("Ping"):
        assert "pong" in machine.succeed("curl --fail --max-time 10 http://${domain}:5244/ping")
        assert "pong" in machine.succeed("curl --fail --max-time 10 https://${domain}/ping")

    with subtest("Get token"):
        result = json.loads(machine.succeed("""
            curl --fail --max-time 10 -X POST --json '{ "username": "admin", "password": "changed-password"}' \
            https://${domain}/api/auth/login
        """))
        token = result['data']['token']

    with subtest("Add local storage"):
        machine.succeed("sudo -u openlist mkdir -p /var/lib/openlist/storage1")
        result = machine.succeed("""
          curl --fail --max-time 10 -X POST --header 'Authorization: %s' \
              --json '{
                "mount_path": "/storage1",
                "order": 0,
                "remark": "",
                "cache_expiration": 30,
                "web_proxy": false,
                "webdav_policy": "native_proxy",
                "down_proxy_url": "",
                "extract_folder": "front",
                "enable_sign": false,
                "driver": "Local",
                "order_by": "name",
                "order_direction": "asc",
                "addition": "{\\"root_folder_path\\":\\"/var/lib/openlist/storage1\\",\\"thumbnail\\":false,\\"thumb_cache_folder\\":\\"\\",\\"show_hidden\\":true,\\"mkdir_perm\\":\\"777\\"}"
              }' 'https://${domain}/api/admin/storage/create'
        """ % token)

    with subtest("Upload and Download"):
        machine.succeed(f"""
          echo HelloWorld > /tmp/hello
          curl --fail --max-time 10 -X PUT --form 'file=@/tmp/hello' \
            --header 'Authorization: {token}' \
            --header 'File-Path: %2Fstorage1%2Fhello' \
            --header 'As-Task: false' \
            'https://${domain}/api/fs/form'
        """)
        result = json.loads(machine.succeed("""
          curl --fail --max-time 10 -X POST --header 'Authorization: %s' \
            --json '{
                "path": "/storage1/hello",
                "password": "",
                "page": 1,
                "per_page": 0,
                "refresh": false
              }' 'https://${domain}/api/fs/get'
        """ % token))
        sign = result['data']['sign']
        assert "HelloWorld" in machine.succeed("curl --fail --max-time 10 'https://${domain}/d/storage1/hello?sign=%s'" % sign)

        # Verify local file
        assert "HelloWorld" in machine.succeed("cat /var/lib/openlist/storage1/hello")
  '';
}
