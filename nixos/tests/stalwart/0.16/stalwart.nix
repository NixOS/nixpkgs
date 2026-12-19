# Rudimentary test checking that the Stalwart server can:
# - receive some message through SMTP submission, then
# - serve this message through IMAP.

let
  certs = import ../../common/acme/server/snakeoil-certs.nix;
  domain = certs.domain;
in
{ lib, ... }:
{
  name = "stalwart-0.16";

  nodes.machine =
    { pkgs, ... }:
    {
      imports = [
        ./stalwart-config.nix
        ../spam-filter.nix
        ../webui.nix
      ];

      environment.systemPackages = [
        (pkgs.writers.writePython3Bin "test-smtp-submission" { } ''
          from smtplib import SMTP_SSL

          with SMTP_SSL("localhost", 465) as smtp:
              smtp.set_debuglevel(1)
              smtp.login("alice", "Aslkjfvnskdjfbn1!")
              smtp.sendmail(
                  "alice@${domain}",
                  "bob@${domain}",
                  """
                      From: alice@${domain}
                      To: bob@${domain}
                      Subject: Some test message

                      This is a test message.
                  """.strip()
              )
        '')

        (pkgs.writers.writePython3Bin "test-imap-read" { } ''
          from imaplib import IMAP4_SSL

          with IMAP4_SSL('localhost') as imap:
              status, [caps] = imap.login('bob', 'Ogisdhlbjknsgfbn1!')
              assert status == 'OK'
              imap.select()
              status, [ref] = imap.search(None, 'ALL')
              assert status == 'OK'
              [msgId] = ref.split()
              status, msg = imap.fetch(msgId, 'BODY[TEXT]')
              assert status == 'OK'
              assert msg[0][1].strip() == b'This is a test message.'
        '')
      ];
    };

  interactive.sshBackdoor.enable = true;

  testScript = # python
    ''
      def wait_for_ports():
        machine.wait_for_open_port(8080)
        machine.wait_for_open_port(25)
        machine.wait_for_open_port(465)
        machine.wait_for_open_port(993)
        machine.wait_for_open_port(995)
        machine.wait_for_open_port(4190)

      machine.wait_for_unit("stalwart.service")
      machine.succeed("systemctl start stalwart-provision.service")
      wait_for_ports()

      machine.succeed("test-smtp-submission")

      with subtest("packaged web interface"):
        for path in ["admin", "account"]:
          machine.wait_until_succeeds(f"curl --fail --silent --location http://localhost:8080/{path}/ | grep '<title>Portal</title>'", timeout=60)

      stalwart_cli = "STALWART_URL=http://localhost:8080 STALWART_USER=fallback_admin STALWART_PASSWORD=hunter2 stalwart-cli"

      def wait_for_rule_priority(priority):
        machine.wait_until_succeeds(f"{stalwart_cli} query SpamRule --json | jq --slurp --exit-status 'flatten | any(.name == \"STWT_SHORT_BAD_HEADERS\" and .priority == {priority})'", timeout=300)

      with subtest("packaged spam filter rules"):
        wait_for_rule_priority(1000)

      # restart stalwart to test rocksdb compaction of existing database
      machine.succeed("systemctl restart stalwart.service")
      wait_for_ports()

      machine.succeed("test-imap-read")

      machine.succeed("curl --fail http://localhost:8080")

      with subtest("changed web interface"):
        machine.succeed("/run/current-system/specialisation/changed-webui/bin/switch-to-configuration test")
        machine.wait_until_succeeds("curl --fail --silent --location http://localhost:8080/admin/ | grep '<title>Changed</title>'", timeout=60)

      with subtest("changed spam filter rules"):
        tag = machine.succeed(f"{stalwart_cli} query SpamTag --json | jq --slurp --raw-output 'flatten | map(select(.tag == \"ABUSE_FROM_INJECTOR\"))[0].id'").strip()
        machine.succeed(f"{stalwart_cli} update SpamTag {tag} --field score=7.5")
        machine.succeed("/run/booted-system/specialisation/changed-spam-filter/bin/switch-to-configuration test")
        wait_for_rule_priority(1234)
        machine.succeed(f"{stalwart_cli} get SpamTag {tag} --json | jq --exit-status '.score == 7.5'")
    '';

  meta = {
    maintainers = with lib.maintainers; [
      hexstella
    ];
  };
}
