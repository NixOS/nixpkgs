{
  config,
  lib,
  pkgs,
  ...
}:

let
  # Public fixtures only; production credentials must never enter the store.
  rootEnvironment = pkgs.writeText "versitygw-test.env" ''
    ROOT_ACCESS_KEY=fixture-root
    ROOT_SECRET_KEY=fixture-root-secret
  '';
  users = pkgs.writeText "versitygw-test-users.json" (
    builtins.toJSON {
      accessAccounts.fixture-reader = {
        access = "fixture-reader";
        secret = "fixture-reader-secret";
        role = "user";
        userID = 1001;
        groupID = 1001;
        projectID = 0;
      };
    }
  );
  policy = pkgs.writeText "versitygw-test-policy.json" (
    builtins.toJSON {
      Version = "2012-10-17";
      Statement = [
        {
          Effect = "Allow";
          Principal.AWS = [ "fixture-reader" ];
          Action = [ "s3:GetObject" ];
          Resource = [ "arn:aws:s3:::test-bucket/*" ];
        }
      ];
    }
  );
  aws = "aws --endpoint-url http://127.0.0.1:7070";
  reader = "AWS_ACCESS_KEY_ID=fixture-reader AWS_SECRET_ACCESS_KEY=fixture-reader-secret ${aws}";
  disabled = (pkgs.nixos { system.stateVersion = lib.trivial.release; }).config;
in
{
  name = "versitygw";

  assertions = [
    {
      assertion = !(disabled.systemd.services ? versitygw) && !(disabled.users.users ? versitygw);
      message = "Disabling VersityGW must not require credentials or create a service or user.";
    }
    {
      assertion = config.nodes.machine.networking.firewall.allowedTCPPorts == [ ];
      message = "VersityGW must not open firewall ports automatically.";
    }
  ]
  ++
    map
      (key: {
        assertion =
          lib.length (
            lib.filter (a: !a.assertion && lib.hasPrefix "services.versitygw." a.message)
              (pkgs.nixos {
                system.stateVersion = lib.trivial.release;
                services.versitygw = {
                  enable = true;
                  rootDirectory = "/srv/versitygw";
                  environmentFile = "/run/secrets/versitygw.env";
                  settings.${key} = "fixture";
                };
              }).config.assertions
          ) == 1;
        message = "VersityGW must reject ${key} in settings.";
      })
      [
        "VGW_IAM_DIR"
        "ROOT_ACCESS_KEY"
        "ROOT_ACCESS_KEY_ID"
        "ROOT_SECRET_KEY"
        "ROOT_SECRET_ACCESS_KEY"
      ];

  defaults = {
    environment.systemPackages = [ pkgs.awscli2 ];
    environment.variables = {
      AWS_ACCESS_KEY_ID = "fixture-root";
      AWS_SECRET_ACCESS_KEY = "fixture-root-secret";
      AWS_DEFAULT_REGION = "us-east-1";
      AWS_EC2_METADATA_DISABLED = "true";
      AWS_PAGER = "";
    };
  };

  nodes.machine = {
    virtualisation.memorySize = 1024;
    services.versitygw = {
      enable = true;
      rootDirectory = "/srv/versitygw data";
      environmentFile = "/run/versitygw-test/root.env";
      usersFile = "/run/versitygw-test/users.json";
      settings = {
        VGW_PORT = "127.0.0.1:7070";
        VGW_ADMIN_PORT = "127.0.0.1:7080";
        VGW_QUIET = true;
        VGW_MAX_REQUESTS = 100;
        VGW_UNUSED = null;
      };
    };
    systemd.tmpfiles.rules = [
      "d /run/versitygw-test 0700 root root -"
      "C /run/versitygw-test/root.env 0600 root root - ${rootEnvironment}"
      "C /run/versitygw-test/users.json 0600 root root - ${users}"
    ];
  };

  nodes.unseeded = {
    virtualisation.memorySize = 1024;
    users.groups.object-storage = { };
    users.users.versitygw.extraGroups = [ "object-storage" ];
    services.versitygw = {
      enable = true;
      rootDirectory = "/srv/s3-%m's data";
      environmentFile = "/run/versitygw-test/root.env";
      settings = {
        VGW_PORT = "127.0.0.1:7070";
        VGW_META_SIDECAR = "/srv/s3-metadata";
        VGW_VERSIONING_DIR = "/srv/s3-versions";
      };
    };
    systemd.tmpfiles.rules = [
      "d /run/versitygw-test 0700 root root -"
      "C /run/versitygw-test/root.env 0600 root root - ${rootEnvironment}"
      "d /srv/s3-metadata 0750 versitygw versitygw -"
      "d /srv/s3-versions 0750 versitygw versitygw -"
    ];
    systemd.services.versitygw.serviceConfig.ReadWritePaths = [
      "/srv/s3-metadata"
      "/srv/s3-versions"
    ];
  };

  testScript =
    { nodes }:
    let
      admin = "${lib.getExe nodes.machine.services.versitygw.package} admin --access fixture-root --secret fixture-root-secret";
      takeoverRule = pkgs.writeText "versitygw-takeover.conf" ''
        z ${
          builtins.toJSON (
            lib.replaceStrings [ "%" ] [ "%%" ] nodes.unseeded.services.versitygw.rootDirectory
          )
        } 0750 versitygw versitygw - -
      '';
    in
    ''
      import shlex

      object_root = shlex.quote(${builtins.toJSON nodes.unseeded.services.versitygw.rootDirectory})
      start_all()
      unseeded.wait_for_unit("versitygw.service")
      unseeded.wait_for_open_port(7070, timeout=60)
      unseeded.succeed("test -d /var/lib/versitygw/iam")
      machine.wait_for_unit("versitygw.service")
      machine.wait_for_open_port(7070)

      with subtest("new object roots and private state have restrictive permissions"):
          assert machine.succeed("stat -c '%U:%G:%a' '/srv/versitygw data'").strip() == "versitygw:versitygw:750"
          assert unseeded.succeed(f"stat -c '%U:%G:%a' {object_root}").strip() == "versitygw:versitygw:750"
          assert machine.succeed("stat -c '%U:%G:%a' /var/lib/versitygw").strip() == "versitygw:versitygw:700"

      with subtest("existing object roots retain administrator-managed permissions"):
          unseeded.succeed(
              "systemctl stop versitygw.service",
              f"chown root:object-storage {object_root}",
              f"chmod 2770 {object_root}",
              f"printf sentinel > {object_root}/sentinel",
              f"chmod 0660 {object_root}/sentinel",
              "systemd-tmpfiles --create /etc/tmpfiles.d/00-nixos.conf",
          )
          attributes = unseeded.succeed(f"stat -c '%U:%G:%a' {object_root}").strip()
          assert attributes == "root:object-storage:2770", attributes
          assert unseeded.succeed(f"stat -c '%U:%G:%a' {object_root}/sentinel").strip() == "root:object-storage:660"
          unseeded.succeed("systemctl start versitygw.service")
          unseeded.wait_for_unit("versitygw.service")
          unseeded.wait_for_open_port(7070)

      with subtest("environment values are rendered without null entries"):
          environment = machine.succeed("systemctl show versitygw.service -p Environment --value").split()
          assert "VGW_QUIET=true" in environment
          assert "VGW_MAX_REQUESTS=100" in environment
          assert not any(value.startswith("VGW_UNUSED=") for value in environment)

      with subtest("admin API is confined to its separate loopback listener"):
          machine.fail("${admin} --endpoint-url http://127.0.0.1:7070 list-users")
          machine.wait_for_open_port(7080, timeout=60)
          assert "fixture-reader" in machine.succeed("${admin} --endpoint-url http://127.0.0.1:7080 list-users")
          listeners = machine.succeed("ss -ltnH 'sport = :7080'").splitlines()
          assert [line.split()[3] for line in listeners] == ["127.0.0.1:7080"]

      with subtest("external sidecar metadata and version storage"):
          unseeded.succeed("${aws} s3api create-bucket --bucket test-bucket")
          unseeded.succeed("${aws} s3api put-bucket-versioning --bucket test-bucket --versioning-configuration Status=Enabled")
          unseeded.succeed("printf first > /tmp/first; printf second > /tmp/second")
          first = unseeded.succeed("${aws} s3api put-object --bucket test-bucket --key versioned --body /tmp/first --metadata revision=first --query VersionId --output text").strip()
          second = unseeded.succeed("${aws} s3api put-object --bucket test-bucket --key versioned --body /tmp/second --metadata revision=second --query VersionId --output text").strip()
          assert first != second
          for version, body in [(first, "first"), (second, "second")]:
              revision = unseeded.succeed(f"${aws} s3api get-object --bucket test-bucket --key versioned --version-id {version} --query Metadata.revision --output text /tmp/retrieved").strip()
              assert revision == body
              assert unseeded.succeed("cat /tmp/retrieved") == body
          unseeded.succeed("test -n \"$(find /srv/s3-metadata -type f -print -quit)\"")
          unseeded.succeed("test -n \"$(find /srv/s3-versions -type f -print -quit)\"")

      with subtest("explicit takeover changes only the object root"):
          unseeded.succeed(
              "systemctl stop versitygw.service",
              "systemd-tmpfiles --create /etc/tmpfiles.d/00-nixos.conf ${takeoverRule}",
          )
          assert unseeded.succeed(f"stat -c '%U:%G:%a' {object_root}").strip() == "versitygw:versitygw:750"
          assert unseeded.succeed(f"stat -c '%U:%G:%a' {object_root}/sentinel").strip() == "root:object-storage:660"
          assert unseeded.succeed(f"cat {object_root}/sentinel") == "sentinel"

      with subtest("runtime credentials, IAM seeding and S3 access"):
          machine.fail("runuser -u versitygw -- test -r /run/versitygw-test/users.json")
          assert machine.succeed("stat -c '%U:%G:%a' /var/lib/versitygw/iam/users.json").strip() == "versitygw:versitygw:600"
          machine.succeed(
              "${aws} s3api create-bucket --bucket test-bucket",
              "printf 'hello, S3' > /tmp/hello",
              "${aws} s3 cp /tmp/hello s3://test-bucket/hello",
              "${aws} s3api put-bucket-policy --bucket test-bucket --policy file://${policy}",
          )
          assert "test-bucket" in machine.succeed("${aws} s3api list-buckets --query 'Buckets[].Name' --output text").split()
          machine.succeed(
              "${reader} s3 cp s3://test-bucket/hello /tmp/retrieved",
              "cmp /tmp/hello /tmp/retrieved",
          )
          assert "AccessDenied" in machine.fail("${reader} s3 cp /tmp/hello s3://test-bucket/forbidden 2>&1")
          machine.succeed("test -f '/srv/versitygw data/test-bucket/hello'")

      with subtest("restart preserves objects and restores the declared account set"):
          machine.succeed("printf '%s' '{\"accessAccounts\":{}}' > /var/lib/versitygw/iam/users.json")
          machine.succeed("systemctl restart versitygw.service")
          machine.wait_for_unit("versitygw.service")
          machine.wait_for_open_port(7070)
          assert "test-bucket" in machine.succeed("${aws} s3api list-buckets --query 'Buckets[].Name' --output text").split()
          machine.succeed(
              "${reader} s3 cp s3://test-bucket/hello /tmp/retrieved",
              "cmp /tmp/hello /tmp/retrieved",
          )
          assert "AccessDenied" in machine.fail("${reader} s3 cp /tmp/hello s3://test-bucket/forbidden 2>&1")

      with subtest("IAM symlink cannot modify a root-owned directory"):
          machine.succeed("systemctl stop versitygw.service")
          machine.succeed("mkdir -m 0755 /root/iam-target; echo sentinel > /root/iam-target/users.json")
          machine.succeed("mv /var/lib/versitygw/iam /var/lib/versitygw/iam-backup")
          machine.succeed("runuser -u versitygw -- ln -s /root/iam-target /var/lib/versitygw/iam")
          status, _ = machine.execute("systemctl start versitygw.service")
          assert status != 0
          assert machine.succeed("stat -c '%U:%G:%a' /root/iam-target").strip() == "root:root:755"
          assert machine.succeed("cat /root/iam-target/users.json").strip() == "sentinel"

      machine.shutdown()
      unseeded.shutdown()
    '';
}
