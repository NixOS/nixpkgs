{
  lib,
  pkgs,
  ...
}:
let
  domain = "example.test";
  ip = "192.168.1.2";
  migrationCertNames = [
    "migration-2.${domain}"
    "migration-3.${domain}"
  ];
  migrationCerts = lib.genAttrs migrationCertNames (_: {
    listenHTTP = ":80";
  });
  migrationTestLego = pkgs.writeShellScriptBin "lego" ''
    if [[ ''${1-} == migrate ]]; then
      printf '1\n' >> /run/acme/test-migration-attempts
      if ! mkdir /run/acme/test-migration-active; then
        touch /run/acme/test-migration-collision
        exit 99
      fi
      trap 'rm -rf /run/acme/test-migration-active' EXIT
      sleep 2
    fi

    ${lib.getExe pkgs.lego} "$@"
  '';
  # Ugly copy from the NixOS module, as we currently don't have access to the account hash from this side
  placeholderEmail = "noemail@example.com";
  mkHash = with builtins; val: lib.substring 0 20 (hashString "sha256" val);
  mkAccountHash =
    acmeServer: data:
    mkHash (
      lib.concatStringsSep " " [
        (toString acmeServer)
        data.accountKeyType
        (if (data.email != null) then data.email else placeholderEmail)
      ]
    );
in
{
  name = "http01-builtin";
  meta = {
    maintainers = lib.teams.acme.members;
    # Hard timeout in seconds. Average run time is about 90 seconds.
    timeout = 300;
  };
  interactive.sshBackdoor.enable = true;

  nodes = {
    # The fake ACME server which will respond to client requests
    acme =
      { nodes, ... }:
      {
        imports = [ ../common/acme/server ];
      };

    builtin =
      { nodes, config, ... }:
      let
        migrationServicePaths =
          cfg:
          (lib.mapAttrs' (
            _: certConf:
            lib.nameValuePair "acme-account-${mkAccountHash certConf.server certConf}" {
              path = lib.mkBefore [ migrationTestLego ];
            }
          ) (lib.filterAttrs (name: _: lib.elem name migrationCertNames) cfg.security.acme.certs));
      in
      {
        imports = [ ../common/acme/client ];
        networking.domain = domain;
        networking.firewall.allowedTCPPorts = [ 80 ];

        # OpenSSL will be used for more thorough certificate validation
        environment.systemPackages = [ pkgs.openssl ];

        security.acme.certs."${config.networking.fqdn}" = {
          extraDomainNames = [ ip ];
          listenHTTP = ":80";
        };

        systemd.targets."renew-triggered" = {
          wantedBy = [ "acme-order-renew-${config.networking.fqdn}.service" ];
          after = [ "acme-order-renew-${config.networking.fqdn}.service" ];
          unitConfig.RefuseManualStart = true;
        };

        specialisation = {
          renew.configuration = {
            # Pebble provides 5 year long certs,
            # needs to be higher than that to test renewal
            security.acme.certs."${config.networking.fqdn}".validMinDays = 9999;
          };

          accountchange.configuration = {
            # Providing an email address is optional
            security.acme.certs."${config.networking.fqdn}".email = null;
          };

          emailplaceholder.configuration = {
            # but Lego will default to this email address, which should not
            # result in any change when configured
            security.acme.certs."${config.networking.fqdn}".email = "noemail@example.com";
          };

          keytype.configuration = {
            security.acme.certs."${config.networking.fqdn}".keyType = "ec256";
          };

          accountkeytype.configuration = {
            security.acme.certs."${config.networking.fqdn}".accountKeyType = "ec384";
          };

          # Perform http-01 test again, but using the pre-24.05 account hashing
          # (see https://github.com/NixOS/nixpkgs/pull/317257)
          # The hash is deterministic in this case - only based on keyType and email.
          # Note: This test is making the assumption that the acme module will create
          # the account directory regardless of internet connectivity or server reachability.
          legacy_account_hash.configuration = {
            security.acme.certs."${config.networking.fqdn}".keyType = "ec256";
            security.acme.defaults.server = lib.mkForce null;
          };

          ocsp_stapling.configuration = {
            security.acme.certs."${config.networking.fqdn}".ocspMustStaple = true;
          };

          preservation.configuration = { };

          migration_serial.configuration = {
            security.acme.maxConcurrentRenewals = 1;
            security.acme.certs = migrationCerts;
            systemd.services = migrationServicePaths config.specialisation.migration_serial.configuration;
          };

          migration_parallel.configuration = {
            security.acme.maxConcurrentRenewals = 10;
            security.acme.certs = migrationCerts;
            systemd.services = migrationServicePaths config.specialisation.migration_parallel.configuration;
          };

          add_domain.configuration = {
            security.acme.certs = {
              "${config.networking.fqdn}" = {
                extraDomainNames = [
                  "builtin-alt.${domain}"
                ];
              };
            };
          };

          remove_domain.configuration = {
            security.acme.certs."${config.networking.fqdn}".extraDomainNames = lib.mkForce [ ip ];
          };

          concurrency.configuration = {
            # Relying on port binding behaviour to assert that concurrency limit
            # prevents > 1 service running at a time.
            security.acme.maxConcurrentRenewals = 1;
            security.acme.certs = {
              "${config.networking.fqdn}" = {
                extraDomainNames = [
                  "builtin-alt.${domain}"
                ];
              };
              "builtin-2.${domain}" = {
                extraDomainNames = [ "builtin-2-alt.${domain}" ];
                listenHTTP = ":80";
              };
              "builtin-3.${domain}".listenHTTP = ":80";
            };
          };

          csr.configuration =
            let
              conf = pkgs.writeText "openssl.csr.conf" ''
                [req]
                default_bits = 2048
                prompt = no
                default_md = sha256
                req_extensions = req_ext
                distinguished_name = dn

                [ dn ]
                CN = ${config.networking.fqdn}

                [ req_ext ]
                subjectAltName = @alt_names

                [ alt_names ]
                DNS.1 = ${config.networking.fqdn}
                IP.1 = ${ip}
              '';
              csrData =
                pkgs.runCommand "csr-and-key"
                  {
                    buildInputs = [ pkgs.openssl ];
                  }
                  ''
                    mkdir -p $out
                    openssl req -new -newkey rsa:2048 -nodes \
                      -keyout $out/key.pem \
                      -out $out/request.csr \
                      -config ${conf}
                  '';
            in
            {
              security.acme.certs."${config.networking.fqdn}" = {
                csr = "${csrData}/request.csr";
                csrKey = "${csrData}/key.pem";
                extraDomainNames = lib.mkForce [ ];
              };
            };
        };
      };
  };

  testScript =
    { nodes, ... }:
    let
      certName = nodes.builtin.networking.fqdn;
      caDomain = nodes.acme.test-support.acme.caDomain;
    in
    # python
    ''
      ${(import ./utils.nix).pythonUtils}

      domain = "${domain}"
      ip = "${ip}"
      jq = "${lib.getExe pkgs.jq}"
      cert = "${certName}"
      cert2 = "builtin-2." + domain
      cert3 = "builtin-3." + domain
      migration_certs = [cert] + ${builtins.toJSON migrationCertNames}
      migration_units = [f"acme-order-renew-{name}.service" for name in migration_certs]
      legacy_account_dir = "/var/lib/acme/.lego/accounts/1ccf607d9aa280e9af00"

      acme.start()
      wait_for_running(acme)
      acme.wait_for_open_port(443)

      with subtest("Boot and acquire a new cert"):
          builtin.start()
          wait_for_running(builtin)

          check_issuer(builtin, cert, "pebble")
          check_domain(builtin, cert, cert)
          check_ip(builtin, cert, ip)

      with subtest("Handles v4 account and certificate state"):
          switch_to(builtin, "migration_serial")
          for migration_cert in migration_certs:
              check_issuer(builtin, migration_cert, "pebble")
              check_domain(builtin, migration_cert, migration_cert)

          switch_to(builtin, "migration_parallel")
          builtin.succeed(f"systemctl start {' '.join(migration_units)}")

          builtin.succeed(
              f"""
              set -euo pipefail

              account_file=$(find /var/lib/acme/.lego/accounts -type f -name account.json -print -quit)
              test -n "$account_file"
              account_dir=$(dirname "$account_file")

              account_id=$(basename "$account_dir")
              key_path="$account_dir/$account_id.key"
              test -f "$key_path"

              mkdir "$account_dir/keys"
              mv "$key_path" "$account_dir/keys/$account_id.key"
              {jq} '{{
                email: .email,
                registration: {{
                  body: (.registration | del(.accountURL)),
                  uri: .registration.accountURL
                }}
              }}' "$account_dir/account.json" > "$account_dir/account.json.tmp"
              mv "$account_dir/account.json.tmp" "$account_dir/account.json"

              {jq} -e '
                .registration.body.status == "valid"
                and (.registration.uri | startswith("https://acme.test/"))
              ' "$account_dir/account.json" > /dev/stderr

              cert_resource=$(find "/var/lib/acme/.lego/{cert}" -type f -name '{cert}.json' -print -quit)
              test -n "$cert_resource"
              {jq} '{{
                domain: .id,
                certUrl: .certUrl,
                certStableUrl: .certStableUrl
              }}' "$cert_resource" > "$cert_resource.tmp"
              mv "$cert_resource.tmp" "$cert_resource"

              chown -R acme:acme /var/lib/acme/.lego/accounts "/var/lib/acme/.lego/{cert}"
              chmod -R u=rwX,g=,o= /var/lib/acme/.lego/accounts
              chmod -R u=rwX,g=rX,o= "/var/lib/acme/.lego/{cert}"
              rm -rf /run/acme/test-migration-*
              """
          )

          builtin.succeed(f"systemctl start {' '.join(migration_units)}")
          builtin.succeed('test "$(wc -l < /run/acme/test-migration-attempts)" -eq 1')
          builtin.succeed("test ! -e /run/acme/test-migration-active")
          builtin.succeed("test ! -e /run/acme/test-migration-collision")
          builtin.succeed(
              f"""
              set -euo pipefail

              account_file=$(find /var/lib/acme/.lego/accounts -type f -name account.json -print -quit)
              test -n "$account_file"
              account_dir=$(dirname "$account_file")

              account_id=$(basename "$account_dir")
              test -f "$account_dir/$account_id.key"
              test ! -e "$account_dir/keys"

              {jq} -e '
                .origin == "migration"
                and .keyType == "EC256"
                and .server == "https://acme.test/dir"
                and .registration.status == "valid"
                and (.registration.accountURL | startswith("https://acme.test/"))
              ' "$account_dir/account.json" > /dev/stderr
              """
          )
          builtin.succeed(f"systemctl start acme-order-renew-{cert}.service")

          check_issuer(builtin, cert, "pebble")
          check_domain(builtin, cert, cert)
          check_ip(builtin, cert, ip)
          for migration_cert in migration_certs[1:]:
              check_issuer(builtin, migration_cert, "pebble")
              check_domain(builtin, migration_cert, migration_cert)

      with subtest("Validate permissions"):
          check_permissions(builtin, cert, "acme")

      with subtest("Check renewal behaviour"):
          # First, test no-op behaviour
          hash = builtin.succeed(f"sha256sum /var/lib/acme/{cert}/cert.pem")
          builtin.succeed(f"systemctl start acme-{cert}.service")
          builtin.succeed(f"systemctl start acme-order-renew-{cert}.service")
          builtin.wait_for_unit("renew-triggered.target")

          hash_after = builtin.succeed(f"sha256sum /var/lib/acme/{cert}/cert.pem")
          assert hash == hash_after, "Certificate was unexpectedly changed"

          builtin.succeed("systemctl stop renew-triggered.target")
          switch_to(builtin, "renew")
          builtin.wait_for_unit("renew-triggered.target")

          check_issuer(builtin, cert, "pebble")
          hash_after = builtin.succeed(f"sha256sum /var/lib/acme/{cert}/cert.pem | tee /dev/stderr")
          assert hash != hash_after, "Certificate was not renewed"
          # old_hash will be used in the preservation tests later
          old_hash = hash_after

          check_permissions(builtin, cert, "acme")

      with subtest("Handles email change correctly"):
          hash = builtin.succeed(f"sha256sum /var/lib/acme/{cert}/cert.pem")

          builtin.succeed("systemctl stop renew-triggered.target")
          switch_to(builtin, "accountchange")
          builtin.wait_for_unit("renew-triggered.target")

          check_issuer(builtin, cert, "pebble")
          # Check that there are now 2 account directories
          builtin.succeed("test $(ls -1 /var/lib/acme/.lego/accounts | tee /dev/stderr | wc -l) -eq 2")
          hash_after = builtin.succeed(f"sha256sum /var/lib/acme/{cert}/cert.pem")
          # Has to do a full run to register account, which creates new certs.
          assert hash != hash_after, "Certificate was not renewed"
          hash = hash_after

          builtin.succeed("systemctl stop renew-triggered.target")
          switch_to(builtin, "emailplaceholder")
          builtin.wait_for_unit("renew-triggered.target")

          # Check that there are still two account directories
          builtin.succeed("test $(ls -1 /var/lib/acme/.lego/accounts | tee /dev/stderr | wc -l) -eq 2")
          hash_after = builtin.succeed(f"sha256sum /var/lib/acme/{cert}/cert.pem")
          assert hash == hash_after, "Implicit to explicit email placeholder renewed the certificate"

          # Remove the new account directory
          builtin.succeed(
              "cd /var/lib/acme/.lego/accounts"
              " && ls -1 --sort=time | tee /dev/stderr | head -1 | xargs rm -rf"
          )

          check_permissions(builtin, cert, "acme")

      with subtest("Correctly implements OCSP stapling"):
          check_stapling(builtin, cert, "${caDomain}", fail=True)

          builtin.succeed("systemctl stop renew-triggered.target")
          switch_to(builtin, "ocsp_stapling")
          builtin.wait_for_unit("renew-triggered.target")

          check_stapling(builtin, cert, "${caDomain}")
          check_permissions(builtin, cert, "acme")

      with subtest("Handles keyType change correctly"):
          check_key_bits(builtin, cert, 384)

          builtin.succeed("systemctl stop renew-triggered.target")
          switch_to(builtin, "keytype")
          builtin.wait_for_unit("renew-triggered.target")

          check_key_bits(builtin, cert, 256)
          # keyType should only change the cert, but not the account
          builtin.succeed("test $(ls -1 /var/lib/acme/.lego/accounts | tee /dev/stderr | wc -l) -eq 1")
          check_permissions(builtin, cert, "acme")

      with subtest("Handles accountKeyType change correctly"):
          hash = builtin.succeed(f"sha256sum /var/lib/acme/{cert}/cert.pem")

          accounts = builtin.succeed("ls -1 /var/lib/acme/.lego/accounts").splitlines()
          assert len(accounts) == 1, "There isn't the 1 expected account"
          old_account = accounts[0]

          builtin.succeed(
              f"openssl pkey -noout -text -in /var/lib/acme/.lego/accounts/{old_account}/acme.test/hostmaster@example.test/hostmaster@example.test.key"
              f" | grep -i Private-Key | grep 256 | tee /dev/stderr",
          )

          builtin.succeed("systemctl stop renew-triggered.target")
          switch_to(builtin, "accountkeytype")
          builtin.wait_for_unit("renew-triggered.target")

          accounts = builtin.succeed("ls -1 /var/lib/acme/.lego/accounts").splitlines()
          assert len(accounts) == 2, "There aren't the 2 expected accounts"
          new_account = list(set(accounts) - set([old_account]))[0]

          builtin.succeed(
              f"openssl pkey -noout -text -in /var/lib/acme/.lego/accounts/{new_account}/acme.test/hostmaster@example.test/hostmaster@example.test.key"
              f" | grep -i Private-Key | grep 384 | tee /dev/stderr",
          )

          # Naming because of conflict with preservation test
          hash_after = builtin.succeed(f"sha256sum /var/lib/acme/{cert}/cert.pem")
          # Has to do a full run to register account, which creates new certs.
          assert hash != hash_after, "Certificate was not renewed"

      with subtest("Reuses generated, valid certs from previous configurations"):
          # Right now, the hash should not match due to the previous test
          hash = builtin.succeed(f"sha256sum /var/lib/acme/{cert}/cert.pem | tee /dev/stderr")
          assert hash != old_hash, "Expected certificate to differ"

          builtin.succeed("systemctl stop renew-triggered.target")
          switch_to(builtin, "preservation")
          builtin.wait_for_unit("renew-triggered.target")

          hash = builtin.succeed(f"sha256sum /var/lib/acme/{cert}/cert.pem | tee /dev/stderr")
          assert hash == old_hash, "Expected certificate to match from older configuration"
          check_permissions(builtin, cert, "acme")

      with subtest("Extend existing cert domains"):
          check_domain(builtin, cert, f"builtin-alt.{domain}", fail=True)

          builtin.succeed("systemctl stop renew-triggered.target")
          switch_to(builtin, "add_domain")
          builtin.wait_for_unit("renew-triggered.target")

          check_issuer(builtin, cert, "pebble")
          check_domain(builtin, cert, f"builtin-alt.{domain}")
          # There should not be a new account folder created
          builtin.succeed("test $(ls -1 /var/lib/acme/.lego/accounts | tee /dev/stderr | wc -l) -eq 2")
          check_permissions(builtin, cert, "acme")

      with subtest("Remove an existing cert domain"):
          builtin.succeed("systemctl stop renew-triggered.target")
          switch_to(builtin, "remove_domain")
          builtin.wait_for_unit("renew-triggered.target")

          check_issuer(builtin, cert, "pebble")
          check_domain(builtin, cert, f"builtin-alt.{domain}", fail=True)
          check_ip(builtin, cert, ip)
          check_permissions(builtin, cert, "acme")

      with subtest("Check account hashing compatibility with pre-24.05 settings"):
          builtin.succeed("systemctl stop renew-triggered.target")
          # Switching will fail, as acme-account-....service fails without internet.
          switch_to(builtin, "legacy_account_hash", fail=True)
          builtin.wait_for_unit("renew-triggered.target")

          builtin.succeed(f"stat {legacy_account_dir} > /dev/stderr && rm -rf {legacy_account_dir}")
          check_permissions(builtin, cert, "acme")

      with subtest("Ensure concurrency limits work"):
          builtin.succeed("systemctl stop renew-triggered.target")
          switch_to(builtin, "concurrency")
          builtin.wait_for_unit("renew-triggered.target")

          check_issuer(builtin, cert3, "pebble")
          check_domain(builtin, cert3, cert3)
          check_permissions(builtin, cert, "acme")

      with subtest("Can renew using a CSR"):
          builtin.succeed(f"systemctl stop acme-{cert}.service")
          builtin.succeed(f"systemctl clean acme-{cert}.service --what=state")

          builtin.succeed("systemctl stop renew-triggered.target")
          switch_to(builtin, "csr")
          builtin.wait_for_unit("renew-triggered.target")

          check_issuer(builtin, cert, "pebble")
          check_ip(builtin, cert, ip)

      with subtest("Generate self-signed certs"):
          acme.shutdown()

          check_issuer(builtin, cert, "pebble")

          builtin.succeed(f"systemctl stop acme-{cert}.service")
          builtin.succeed(f"systemctl clean acme-{cert}.service --what=state")
          builtin.succeed(f"systemctl start acme-{cert}.service")

          check_issuer(builtin, cert, "minica")
          check_domain(builtin, cert, cert)

      with subtest("Validate permissions (self-signed)"):
          check_permissions(builtin, cert, "acme")

      with subtest("Check that only the intended number of accounts was created"):
        acme.succeed("journalctl -u pebble.service -g \"There are now 3 accounts in memory\" --no-pager")
        acme.fail("journalctl -u pebble.service -g \"There are now 4 accounts in memory\" --no-pager")
    '';
}
