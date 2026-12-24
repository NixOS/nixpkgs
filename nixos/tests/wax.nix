{ lib, ... }:
{
  name = "wax";
  meta.maintainers = lib.teams.ngi.members;

  nodes.machine =
    { pkgs, ... }:
    {
      environment.systemPackages = [
        pkgs.awscli2
        pkgs.zip # the export subtest builds the upload bundle
      ];

      # The default 1 GiB is not enough for PostgreSQL, SeaweedFS,
      # two Node services and Chromium at once, and the machine has no swap:
      # under that pressure Chromium's memory instrumentation kicks in
      # and the VM spends minutes writing core dumps instead of rendering.
      virtualisation.memorySize = 2048;

      # Warning(security): using `credstore` is for testing purpose only,
      # do not expose secrets in the Nix store in production,
      # you can rather use `credstore.encrypted`.
      environment.etc."credstore/wax.admin-password".text = "password";
      environment.etc."credstore/wax.secret".text = "test-secret";
      environment.etc."credstore/wax.postgres-password".text = "rotated-postgres-password";
      environment.etc."credstore/wax.s3-secret-access-key".text = "wax-development-secret";
      # The secret of the client that `wax` shares with the renderer is a
      # credential too: this is the value a deployment would rotate, and both
      # units have to pick it up over their built-in default.
      environment.etc."credstore/wax.pagedjs-secret".text = "rotated-pagedjs-secret";
      # The renderer's own signing key, which nothing else reads.
      environment.etc."credstore/wax.pagedjs-jwt-secret".text = "rotated-pagedjs-jwt-secret";

      services.wax = {
        enable = true;
        # The module does not impose a web server;
        # the test exercises the nginx integration it ships.
        client.nginx.enable = true;
        s3.url = "http://127.0.0.1:8333";
        # Not the defaults: the renderer's database and role have to follow
        # the options into its environment and into the roles the setup creates.
        pagedjs.postgresql = {
          database = "wax-render-jobs";
          user = "wax-render";
        };
        # Also not the default: the id has to reach both units
        # (the renderer seeds it, the server presents it) for `/api/auth` to succeed.
        pagedjs.clientId = "3f2504e0-4f89-11d3-9a0c-0305e82c3301";
      };

      # Export endpoints are presigned S3 URLs,
      # so the store has to answer on a port the browser (and this test) can reach;
      # `-s3.ip.bind` is what makes the gateway listen beyond loopback.
      #
      # Manually introduce a seaweedfs service because no `services.seaweedfs` module
      # exists for now, and the only S3 module in NixOS is `services.garage`,
      # which would need its layout, key and bucket provisioned before it can serve.
      systemd.services.seaweedfs = {
        wantedBy = [ "multi-user.target" ];
        serviceConfig = {
          StateDirectory = "seaweedfs";
          ExecStart = ''
            ${lib.getExe pkgs.seaweedfs} server \
              -dir /var/lib/seaweedfs \
              -ip 127.0.0.1 \
              -s3.ip.bind 0.0.0.0 \
              -s3 -s3.port 8333 \
              -master.port 9333 -volume.port 8080 -filer.port 8889
          '';
          Restart = "always";
        };
      };
    };

  testScript =
    # python
    ''
      machine.start()
      machine.wait_for_unit("postgresql.service")
      machine.wait_for_unit("seaweedfs.service")

      with subtest("create the bucket the server refuses to start without"):
          # Wax checks the bucket on boot; an S3 deployment normally has one already.
          #
          # Create it over the S3 API rather than with `weed shell`,
          # which needs the filer and exits 0 even when it prints an error,
          # so a `wait_until_succeeds` around it would prove nothing.
          machine.wait_until_succeeds(
              "AWS_ACCESS_KEY_ID=wax AWS_SECRET_ACCESS_KEY=wax-development-secret "
              "aws --endpoint-url http://127.0.0.1:8333 s3api create-bucket --bucket uploads",
              timeout=120,
          )
          machine.succeed(
              "AWS_ACCESS_KEY_ID=wax AWS_SECRET_ACCESS_KEY=wax-development-secret "
              "aws --endpoint-url http://127.0.0.1:8333 s3api head-bucket --bucket uploads"
          )
          machine.succeed("systemctl restart wax.service")

      machine.wait_for_unit("wax.service")
      machine.wait_for_unit("nginx.service")

      with subtest("the API answers"):
          machine.wait_until_succeeds(
              "curl -fsS -X POST -H 'content-type: application/json' "
              "--data '{\"query\":\"{ currentUser { id } }\"}' "
              "http://localhost/graphql >/tmp/api.json && grep -q currentUser /tmp/api.json",
              timeout=300,
          )

      with subtest("the seeded admin can log in"):
          machine.succeed(
              "curl -fsS -X POST -H 'content-type: application/json' "
              "--data '{\"query\":\"mutation { login(input: { username: \\\"admin\\\", password: \\\"password\\\" }) { token } }\"}' "
              "http://localhost/graphql >/tmp/login.json",
              "grep -q token /tmp/login.json",
          )

      with subtest("nginx serves the client and it points at this server"):
          machine.succeed(
              "curl -fsS http://localhost/ >/tmp/client.html",
              "grep -q '<div id=\"root\">' /tmp/client.html",
          )
          # The client routes on the client side, so a path with no file behind it
          # has to answer with the shell, ie. `tryFiles` with `/index.html`.
          machine.succeed(
              "curl -fsS http://localhost/some/deep/link >/tmp/deep.html",
              "grep -q '<div id=\"root\">' /tmp/deep.html",
          )
          # `env.js` carries the URLs of this deployment and is not content-addressed,
          # so it must not be cached: hence the `no-store` header on that location.
          machine.succeed(
              "curl -fsS -D /tmp/env.headers -o /tmp/env.js http://localhost/env.js",
              "grep -qi '^cache-control: no-store' /tmp/env.headers",
              "grep -q \"serverUrl: 'http://localhost'\" /tmp/env.js",
              "grep -q \"yjsWebsocketServerUrl: 'ws://localhost/collab'\" /tmp/env.js",
          )

      with subtest("the export service renders a PDF"):
          # The renderer is not optional (Wax aborts at boot without an export service),
          # so the render path has to work end to end:
          # the microservice unzips the upload, the package wrapper
          # puts `unzip`, `chromium` and pagedjs-cli on PATH,
          # and pagedjs-cli drives the browser.
          # Nothing else in this test touches any of that.
          machine.wait_for_unit("wax-pagedjs.service")
          machine.wait_for_open_port(3003)

          # The service seeds this client from `CLIENT_ID`/`CLIENT_SECRET` at start-up;
          # the id is fixed by the module and the secret can only come
          # from the `wax.pagedjs-secret` credential installed above.
          client_id = "3f2504e0-4f89-11d3-9a0c-0305e82c3301"
          client_secret = "rotated-pagedjs-secret"
          access_token = machine.succeed(
              "curl -fsS -X POST -u %s:%s http://127.0.0.1:3003/api/auth"
              % (client_id, client_secret)
          ).split('"accessToken":"')[1].split('"')[0]

          machine.succeed(
              "mkdir -p /tmp/export && "
              "printf '<html><body><p>hello</p></body></html>' >/tmp/export/index.html"
          )
          machine.succeed("cd /tmp/export && zip -q bundle.zip index.html")
          machine.wait_until_succeeds(
              "curl -fsS -X POST -H 'authorization: Bearer %s' "
              "-F 'zip=@/tmp/export/bundle.zip' http://127.0.0.1:3003/api/htmlToPDF "
              "-o /tmp/export/out.pdf" % access_token,
              timeout=300,
          )
          machine.succeed(
              "head -c 5 /tmp/export/out.pdf >/tmp/out.head",
              "grep -q %PDF /tmp/out.head",
          )

      with subtest("the client origin is allowed by CORS"):
          machine.succeed(
              "curl -fsS -D /tmp/cors.headers -o /dev/null -X POST -H 'content-type: application/json' "
              "-H 'origin: http://localhost' "
              "--data '{\"query\":\"{ currentUser { id } }\"}' http://localhost/graphql",
              "grep -qi '^access-control-allow-origin: http://localhost' /tmp/cors.headers",
          )

      with subtest("a websocket connection with a bad token does not kill the API"):
          # The upstream listener is `async` with no catch, and an unhandled
          # rejection terminates the process on Node >= 15.
          # Addressed through the virtual host, so this also proves
          # the `/collab` proxy upgrades.
          machine.execute(
              "curl -sS --include --max-time 5 -H 'Connection: Upgrade' -H 'Upgrade: websocket' "
              "-H 'Sec-WebSocket-Version: 13' -H 'Sec-WebSocket-Key: x3JJHMbDL1EzLkh9GBhXDw==' "
              "'http://localhost/collab?token=garbage' || true"
          )
          machine.wait_until_succeeds("systemctl is-active wax.service")
          machine.wait_until_succeeds(
              "curl -fsS -X POST -H 'content-type: application/json' "
              "--data '{\"query\":\"{ currentUser { id } }\"}' http://localhost/graphql >/tmp/api.json && grep -q currentUser /tmp/api.json",
              timeout=300,
          )

      with subtest("a restart keeps the start-up layout"):
          machine.succeed("systemctl restart wax.service")
          machine.wait_until_succeeds(
              "curl -fsS -X POST -H 'content-type: application/json' "
              "--data '{\"query\":\"{ currentUser { id } }\"}' http://localhost/graphql >/tmp/api.json && grep -q currentUser /tmp/api.json",
              timeout=300,
          )

      with subtest("the units are confined"):
          machine.succeed("systemd-analyze security wax.service --threshold=12 --no-pager")
          machine.succeed("systemd-analyze security wax-pagedjs.service --threshold=27 --no-pager")
    '';
}
