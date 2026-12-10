# The external networks require real accounts. Exercise the Matrix side of each
# bridge without logging in to Telegram, Signal, or WhatsApp.
{ bridgeType }:
{ lib, pkgs, ... }:
let
  unit = "mautrix-${bridgeType}";
  dataDir = "/var/lib/${unit}";
  rotationEnv = "/run/${unit}-tokens.env";
  failureEnv = "/run/${unit}-registration-failure.env";
  nativeEnv = "/run/${unit}-native.env";
  encryption = {
    allow = false;
    default = false;
    require = false;
  };
in
{
  name = unit;
  meta.maintainers = pkgs.${unit}.meta.maintainers;

  nodes.machine = {
    # Signal also runs alongside a second bridge to exercise how their
    # independent Synapse unit definitions compose.
    imports = lib.optional (bridgeType == "signal") {
      services.mautrix-whatsapp = {
        enable = true;
        settings.bridge.permissions."@alice:homeserver" = "user";
      };
    };

    services.matrix-synapse = {
      enable = true;
      settings = {
        server_name = "homeserver";
        database.name = "sqlite3";
        enable_registration = true;
        # Test-only: no registration verification is needed in the isolated VM.
        enable_registration_without_verification = true;
        listeners = [
          {
            bind_addresses = [
              "127.0.0.1"
              "::1"
            ];
            port = 8008;
            type = "http";
            tls = false;
            resources = [ { names = [ "client" ]; } ];
          }
        ];
      };
    };

    services.${unit} = {
      enable = true;
      environmentFiles = [
        (pkgs.writeText "mautrix-test-first.env" ''
          BOT_DISPLAYNAME="First bridge bot"
        '')
        (pkgs.writeText "mautrix-test-secrets.env" ''
          BOT_DISPLAYNAME="Test bridge bot"
          MAUTRIX_BRIDGE_LOGIN_SHARED_SECRET=as_token:fallback
          MAUTRIX_${lib.toUpper bridgeType}_BRIDGE_LOGIN_SHARED_SECRET=as_token:double-puppet-test-secret
          TELEGRAM_API_ID=123456
          TELEGRAM_API_HASH=0123456789abcdef0123456789abcdef
          TGCFG_APPSERVICE__PORT_FILE=${pkgs.writeText "mautrix-test-port" "29317\n"}
          MEDIA_KEY=
        '')
      ]
      ++ lib.optional (bridgeType == "whatsapp") rotationEnv
      ++ lib.optional (bridgeType == "telegram") nativeEnv
      ++ [ failureEnv ];
      legacySenderLocalpart = lib.mkIf (bridgeType == "signal") "legacy_sender";
      settings = {
        inherit encryption;
        logging.writers = [
          {
            type = "stdout";
            format = "$FAILURE_SECRET";
            time_format = " ";
          }
        ];
        appservice.as_token = lib.mkIf (bridgeType == "whatsapp") "$AS_TOKEN";
        appservice.hs_token = lib.mkIf (bridgeType == "whatsapp") "$HS_TOKEN";
        env_config_prefix = lib.mkIf (bridgeType == "telegram") "TGCFG_";
        public_media = lib.mkIf (bridgeType == "telegram") {
          enabled = "json::$MEDIA_ENABLED";
          signing_key = "$MEDIA_KEY";
        };
        # A successful ping to 29317 requires the upstream env override.
        appservice.port = lib.mkIf (bridgeType == "telegram") 29316;
        appservice.address = lib.mkIf (bridgeType == "telegram") "http://127.0.0.1:29317";
        network = lib.optionalAttrs (bridgeType == "telegram") {
          api_id = "json::$TELEGRAM_API_ID";
          api_hash = "$TELEGRAM_API_HASH";
        };
        appservice.bot.displayname = "$BOT_DISPLAYNAME";
        bridge = {
          command_prefix = "!test";
          permissions."@alice:homeserver" = "user";
        };
      };
    };

    systemd.services.${unit}.serviceConfig.ExecStartPost = [
      (lib.escapeShellArgs [
        "${pkgs.ffmpeg-headless}/bin/ffmpeg"
        "-v"
        "error"
        "-f"
        "lavfi"
        "-i"
        "color=size=16x16:duration=0.1"
        "-frames:v"
        "1"
        "-f"
        "null"
        "-"
      ])
    ]
    ++ lib.optional (bridgeType == "telegram") (
      lib.escapeShellArgs [
        "${lib.getExe pkgs.lottieconverter}"
        "${pkgs.writeText "mautrix-test.lottie.json" ''{"v":"5.7.4","fr":30,"ip":0,"op":10,"w":16,"h":16,"nm":"Comp 1","ddd":0,"assets":[],"layers":[]}''}"
        "-"
        "gif"
        "16x16"
        "10"
      ]
    );

    systemd.tmpfiles.rules =
      lib.optionals (bridgeType == "signal") [
        "d ${dataDir} 0750 ${unit} ${unit} -"
        ''f ${dataDir}/signal-registration.yaml 0600 ${unit} ${unit} - {"as_token":"legacy-as-token","hs_token":"legacy-hs-token","sender_localpart":"legacy_sender"}''
        "d /var/lib/mautrix-whatsapp 0750 mautrix-whatsapp mautrix-whatsapp -"
        ''f /var/lib/mautrix-whatsapp/whatsapp-registration.yaml 0600 mautrix-whatsapp mautrix-whatsapp - {"as_token":"legacy-whatsapp-as","hs_token":"legacy-whatsapp-hs","sender_localpart":"unverified_sender"}''
      ]
      ++ lib.optional (bridgeType == "whatsapp") (
        "C ${rotationEnv} 0600 root root - "
        + pkgs.writeText "initial-bridge-tokens" ''
          AS_TOKEN=
          HS_TOKEN=
        ''
      )
      ++ lib.optional (bridgeType == "telegram") "f ${nativeEnv} 0600 root root - MEDIA_ENABLED=false"
      ++ [
        "f ${failureEnv} 0600 root root - FAILURE_SECRET=pretty-colored"
      ];

    environment.systemPackages = [
      pkgs.curl
      pkgs.jq
      pkgs.yq
    ];
  };

  testScript =
    { nodes, ... }:
    let
      appservicePort =
        if bridgeType == "telegram" then
          "29317"
        else
          toString nodes.machine.services.${unit}.settings.appservice.port;
      registrationFile = nodes.machine.services.${unit}.registrationFile;
      whatsappRegistration = nodes.machine.services.mautrix-whatsapp.registrationFile;
    in
    ''
      import json
      import shlex
      from urllib.parse import quote

      def api_command(method, path, data=None, token=None):
          args = ["curl", "--fail", "--silent", "--show-error", "-X", method]
          if token:
              args += ["-H", f"Authorization: Bearer {token}"]
          if data is not None:
              args += ["-H", "Content-Type: application/json", "--data", json.dumps(data)]
          args += ["http://127.0.0.1:8008/_matrix/client/" + path]
          return shlex.join(args)

      def api(method, path, data=None, token=None):
          return json.loads(machine.succeed(api_command(method, path, data, token)))

      def config_value(expression):
          return machine.succeed(f"yq -r {shlex.quote(expression)} ${dataDir}/config.yaml").strip()

      def ping_bridge():
          machine.wait_until_succeeds(api_command(
              "POST", "v1/appservice/${bridgeType}/ping?user_id=" + quote(bot_id, safe=""),
              {}, as_token,
          ))

      start_all()
      bot_id = "@${bridgeType}bot:homeserver"

      with subtest("cold boot registers the bridge before Synapse starts"):
          machine.wait_for_unit("matrix-synapse.service")
          machine.wait_for_unit("${unit}-registration.service")
          machine.wait_for_unit("${unit}.service")
          machine.wait_for_open_port(${appservicePort})
          listeners = machine.succeed("ss -H -ltn 'sport = :${appservicePort}'").splitlines()
          assert [line.split()[3] for line in listeners] == ["127.0.0.1:${appservicePort}"]
          as_token = config_value(".appservice.as_token")
          hs_token = config_value(".appservice.hs_token")
          assert as_token and hs_token
          ping_bridge()

      with subtest("systemd sandboxing"):
          assert machine.succeed("systemctl show -p PrivateNetwork --value ${unit}-registration.service").strip() == "yes"
          machine.succeed("systemctl cat ${unit}-registration.service | grep -q '^PrivateUsers=full$'")
          assert machine.succeed("systemctl show -p PrivateNetwork --value ${unit}.service").strip() == "no"
          registration_hardening = machine.succeed(
              "systemctl show ${unit}-registration.service -p CapabilityBoundingSet -p ProtectProc "
              "-p ProcSubset -p RemoveIPC -p RestrictAddressFamilies -p RestrictNamespaces"
          ).splitlines()
          expected_registration_hardening = [
              "CapabilityBoundingSet=",
              "ProtectProc=invisible",
              "ProcSubset=pid",
              "RemoveIPC=yes",
              "RestrictAddressFamilies=AF_UNIX",
              "RestrictNamespaces=yes",
          ]
          assert all(line in registration_hardening for line in expected_registration_hardening), registration_hardening
          daemon_hardening = machine.succeed(
              "systemctl show ${unit}.service -p MemoryDenyWriteExecute -p ProtectProc -p ProcSubset -p RemoveIPC "
              "-p RestrictAddressFamilies -p RestrictNamespaces"
          ).splitlines()
          expected_daemon_hardening = [
              "MemoryDenyWriteExecute=yes",
              "ProtectProc=invisible",
              "ProcSubset=pid",
              "RemoveIPC=yes",
              "RestrictAddressFamilies=AF_INET AF_INET6 AF_UNIX",
              "RestrictNamespaces=yes",
          ]
          assert all(line in daemon_hardening for line in expected_daemon_hardening), daemon_hardening

      with subtest("tokens, environment files, and registration permissions"):
          registration = json.loads(machine.succeed("yq . ${registrationFile}"))
          assert registration["as_token"] == as_token
          assert registration["hs_token"] == hs_token
          if "${bridgeType}" == "signal":
              assert (as_token, hs_token) == ("legacy-as-token", "legacy-hs-token")
              assert registration["sender_localpart"] == "legacy_sender"
              second_registration = json.loads(machine.succeed("yq . ${whatsappRegistration}"))
              assert second_registration["sender_localpart"] != "unverified_sender"
              assert second_registration["as_token"] == "legacy-whatsapp-as"
          assert registration["rate_limited"] is False
          assert config_value(".homeserver.domain") == "homeserver"
          assert config_value(".homeserver.address") == "http://127.0.0.1:8008"
          assert config_value(".appservice.bot.displayname") == "Test bridge bot"
          assert json.loads(config_value(".bridge.permissions")) == {"@alice:homeserver": "user"}
          assert config_value(".double_puppet.secrets[\"homeserver\"]") == "as_token:double-puppet-test-secret"
          pid = machine.succeed("systemctl show -p MainPID --value ${unit}.service").strip()
          env_entries = f"tr '\\0' '\\n' </proc/{pid}/environ"
          if "${bridgeType}" == "telegram":
              machine.succeed(env_entries + " | grep -q '^TGCFG_APPSERVICE__PORT_FILE='")
          else:
              machine.fail(env_entries + " | grep -q '^BOT_DISPLAYNAME='")
              machine.fail(env_entries + " | grep -q '^MAUTRIX_.*BRIDGE_LOGIN_SHARED_SECRET='")
          assert machine.succeed("stat -c %a ${dataDir}/config.yaml").strip() == "600"
          assert machine.succeed("stat -c %a ${registrationFile}").strip() == "640"
          machine.succeed("su matrix-synapse -s /bin/sh -c 'test -r ${registrationFile}'")
          machine.fail("su matrix-synapse -s /bin/sh -c 'test -r ${dataDir}/config.yaml'")
          machine.fail("su matrix-synapse -s /bin/sh -c 'test -r ${dirOf registrationFile}/config.yaml'")
          machine.fail("su ${unit} -s /bin/sh -c 'test -w ${registrationFile}'")
          machine.fail("su ${unit} -s /bin/sh -c 'test -w ${dirOf registrationFile}'")
          # Old installations can have a group-readable database. Check access
          # to the actual SQLite file without relying on migration to chmod it.
          machine.succeed("chmod 0640 ${dataDir}/${unit}.db")
          machine.fail("su matrix-synapse -s /bin/sh -c 'test -r ${dataDir}/${unit}.db'")

      with subtest("the bridge bot answers Matrix messages without an external account"):
          token = api("POST", "v3/register", {
              "username": "alice", "password": "test-password",
              "auth": {"type": "m.login.dummy"},
          })["access_token"]
          room = api("POST", "v3/createRoom", {
              "is_direct": True, "invite": [bot_id],
              "preset": "trusted_private_chat",
          }, token)["room_id"]
          room_path = "v3/rooms/" + quote(room, safe="")
          api("PUT", room_path + "/send/m.room.message/help", {
              "msgtype": "m.text", "body": "!test help",
          }, token)
          messages = api_command("GET", room_path + "/messages?dir=b&limit=20", token=token)
          machine.wait_until_succeeds(
              messages + " | jq -e " + shlex.quote(
                  'any(.chunk[]; .sender == "' + bot_id + '" and .type == "m.room.message")'
              )
          )

      with subtest("regenerating registration and restarting preserves tokens"):
          machine.succeed("systemctl restart ${unit}-registration.service")
          machine.succeed("systemctl restart ${unit}.service")
          machine.wait_for_unit("${unit}.service")
          assert config_value(".appservice.as_token") == as_token
          assert config_value(".appservice.hs_token") == hs_token
          registration = json.loads(machine.succeed("yq . ${registrationFile}"))
          assert registration["as_token"] == as_token
          assert registration["hs_token"] == hs_token
          ping_bridge()
    ''
    + lib.optionalString (bridgeType == "whatsapp") ''

      with subtest("failed preparation leaves the last published registration and config intact"):
          machine.succeed("systemctl stop ${unit}.service")
          checksum = "sha256sum ${registrationFile} ${dirOf registrationFile}/config.yaml"
          previous = machine.succeed(checksum)
          # An incomplete update: the required HS_TOKEN is absent.
          machine.succeed("echo AS_TOKEN=new-test-as-token > ${rotationEnv}")
          machine.fail("systemctl restart ${unit}-registration.service")
          assert machine.succeed(checksum) == previous
          assert not machine.succeed("find ${dirOf registrationFile} -name '.stage.*' -print").strip()
          machine.succeed("systemctl is-active matrix-synapse.service")

      with subtest("rotating both tokens reloads the bridge and Synapse"):
          old_as, old_hs = as_token, hs_token
          as_token, hs_token = "new-test-as-token", "new-test-hs-token"
          machine.succeed(f"printf '%s\\n' AS_TOKEN={as_token} HS_TOKEN={hs_token} > ${rotationEnv}")
          machine.succeed("systemctl restart ${unit}-registration.service")
          machine.succeed("systemctl restart matrix-synapse.service")
          machine.succeed("systemctl start ${unit}.service")
          ping_bridge()
          assert config_value(".appservice.as_token") == as_token
          assert config_value(".appservice.hs_token") == hs_token

          def ping_status(url, token):
              cmd = shlex.join(["curl", "-sS", "-o", "/dev/null", "-w", "%{http_code}",
                                "-H", f"Authorization: Bearer {token}", "-H", "Content-Type: application/json",
                                "--data", "{}", url])
              return machine.succeed(cmd).strip()

          synapse_ping = "http://127.0.0.1:8008/_matrix/client/v1/appservice/${bridgeType}/ping?user_id=" + quote(bot_id, safe="")
          bridge_ping = "http://127.0.0.1:${appservicePort}/_matrix/app/v1/ping"
          assert ping_status(synapse_ping, old_as) in ("401", "403")
          assert ping_status(bridge_ping, hs_token) == "200"
          assert ping_status(bridge_ping, old_hs) in ("401", "403")
    ''
    + lib.optionalString (bridgeType == "telegram") ''

      with subtest("reject token overrides and empty media keys without publishing"):
          checksum = "sha256sum ${registrationFile} ${dirOf registrationFile}/config.yaml"
          previous = machine.succeed(checksum)
          machine.succeed("systemctl stop ${unit}.service")
          for assignment in [
              "TGCFG_APPSERVICE__AS_TOKEN=wrong-token",
              "TGCFG_APPSERVICE__HS_TOKEN_FILE=/unused",
          ]:
              # Each iteration deliberately fails two units. Clear their start
              # counters so a fast VM exercises the validator, not rate limits.
              machine.succeed("systemctl stop ${unit}.service")
              machine.succeed("systemctl reset-failed ${unit}.service ${unit}-registration.service")
              machine.succeed(shlex.join(["printf", "%s\\n", "MEDIA_ENABLED=false", assignment]) + " > ${nativeEnv}")
              # Starting the daemon alone must also fail against a previously
              # generated registration if the environment file changed.
              machine.fail("systemctl start ${unit}.service")
              machine.fail("systemctl restart ${unit}-registration.service")
              expected = shlex.quote(f"Native override {assignment.split('=', 1)[0]} is not supported")
              for service in ("${unit}.service", "${unit}-registration.service"):
                  machine.succeed(f"journalctl -u {service} -n 25 --no-pager | grep -Fq {expected}")
              assert machine.succeed(checksum) == previous
              machine.succeed("printf 'MEDIA_ENABLED=false\\n' > ${nativeEnv}")
              machine.succeed("systemctl start ${unit}-registration.service")
          machine.succeed("printf 'MEDIA_ENABLED=true\\n' > ${nativeEnv}")
          machine.succeed("systemctl reset-failed ${unit}-registration.service")
          machine.fail("systemctl restart ${unit}-registration.service")
          machine.succeed("journalctl -u ${unit}-registration.service -n 25 --no-pager | grep -q 'Set a persistent public_media.signing_key'")
          assert machine.succeed(checksum) == previous
          machine.succeed("printf 'MEDIA_ENABLED=false\\n' > ${nativeEnv}")
          machine.succeed("systemctl start ${unit}-registration.service")
          machine.succeed("systemctl start ${unit}.service")
          ping_bridge()

      with subtest("a legacy NixOS installation is stopped before opening the database"):
          machine.succeed("systemctl stop ${unit}.service")
          before = machine.succeed("sha256sum ${dataDir}/${unit}.db")
          machine.succeed("install -m0600 -o ${unit} /dev/null ${dataDir}/config.json")
          machine.succeed("systemctl start ${unit}.service")
          assert machine.succeed("systemctl show -p Result --value ${unit}.service").strip() == "exec-condition"
          assert machine.succeed("sha256sum ${dataDir}/${unit}.db") == before
          # A migrated DB with the old config archived starts normally.
          machine.succeed("mv ${dataDir}/config.json /root/ && systemctl start ${unit}.service")
          ping_bridge()
    ''
    + ''

      with subtest("a missing first registration fails cleanly"):
          machine.succeed("systemctl stop ${unit}.service")
          machine.succeed("systemctl stop matrix-synapse.service")
          machine.succeed("rm ${registrationFile}")
          machine.succeed("printf 'UNRELATED=1\\n' > ${failureEnv}")
          machine.fail("systemctl restart ${unit}-registration.service")
          machine.fail("test -e ${registrationFile}")
          machine.succeed("systemctl start matrix-synapse.service")
          machine.fail("systemctl is-active --quiet matrix-synapse.service")
          assert machine.succeed("systemctl show -p Result --value matrix-synapse.service").strip() == "exec-condition"
          machine.succeed(
              "journalctl -u matrix-synapse.service --no-pager -n 50 "
              "| grep -Fq 'Mautrix registration file ${registrationFile} is missing, empty, or unreadable.'"
          )
          machine.succeed("printf 'FAILURE_SECRET=pretty-colored\\n' > ${failureEnv}")
          if "${bridgeType}" == "signal":
              imported = "/run/${unit}-import-registration/registration.yaml"
              machine.succeed(f"cp -p {imported} {imported}.verified")
              machine.succeed(f"""yq -Y '.sender_localpart = "different_sender"' {imported}.verified > {imported}""")
              machine.fail("systemctl restart ${unit}-registration.service")
              machine.fail("test -e ${registrationFile}")
              machine.succeed("journalctl -u ${unit}-registration.service -n 25 --no-pager | grep -q 'does not match legacySenderLocalpart'")
              machine.succeed(f"mv {imported}.verified {imported}")
          machine.succeed("systemctl restart ${unit}-registration.service")
          machine.succeed("systemctl start matrix-synapse.service")
          machine.succeed("systemctl start ${unit}.service")
          as_token = config_value(".appservice.as_token")
          ping_bridge()
    ''
    + lib.optionalString (bridgeType == "signal") ''

      with subtest("Synapse checks registrations from both bridge modules"):
          machine.succeed("systemctl stop matrix-synapse.service")
          machine.succeed("mv ${whatsappRegistration} ${whatsappRegistration}.bak")
          machine.succeed("systemctl start matrix-synapse.service")
          assert machine.succeed("systemctl show -p Result --value matrix-synapse.service").strip() == "exec-condition"
          machine.succeed(
              "journalctl -u matrix-synapse.service --no-pager -n 50 "
              "| grep -Fq 'Mautrix registration file ${whatsappRegistration} is missing, empty, or unreadable.'"
          )
          machine.succeed("mv ${whatsappRegistration}.bak ${whatsappRegistration}")
          machine.succeed("systemctl start matrix-synapse.service")
          ping_bridge()
          whatsapp_token = machine.succeed("yq -r .as_token ${whatsappRegistration}").strip()
          machine.wait_until_succeeds(api_command(
              "POST", "v1/appservice/whatsapp/ping?user_id=" + quote("@whatsappbot:homeserver", safe=""),
              {}, whatsapp_token,
          ))
    '';
}
