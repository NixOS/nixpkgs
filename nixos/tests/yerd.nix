# The machine has no network, so it has no PHP: the site answers with an error,
# but curl fails before that if it does not trust the certificate.
{ lib, pkgs, ... }:

let
  # The daemon creates its CA on the first start. Do that here, so that the
  # machine can trust the certificate.
  ca = pkgs.runCommand "yerd-test-ca" { nativeBuildInputs = [ pkgs.yerd ]; } ''
    export HOME=$PWD/home XDG_RUNTIME_DIR=$PWD/run
    mkdir -p $HOME $out
    mkdir -m 700 $XDG_RUNTIME_DIR
    yerdd serve &
    daemon=$!
    for _ in $(seq 300); do
      yerd ping && break
      sleep 0.1
    done
    cp $HOME/.local/share/yerd/ca.{cert,key}.pem $out/
    kill $daemon
    wait $daemon || true
  '';
in
{
  name = "yerd";
  meta.maintainers = with lib.maintainers; [ kylekanderson ];

  nodes.machine = {
    programs.yerd = {
      enable = true;
      caCertificate = "${ca}/ca.cert.pem";
    };
    environment.systemPackages = [ pkgs.curl ];
    users.users.alice = {
      isNormalUser = true;
      uid = 1000;
    };
  };

  testScript = ''
    def alice(command):
        return f"su - alice -c 'XDG_RUNTIME_DIR=/run/user/1000 {command}'"

    machine.wait_for_unit("multi-user.target")
    machine.succeed(
        "install -d -o alice -g users /home/alice/.local /home/alice/.local/share",
        "install -d -o alice -g users /home/alice/.local/share/yerd",
        "install -o alice -g users -m 644 ${ca}/ca.cert.pem /home/alice/.local/share/yerd/",
        "install -o alice -g users -m 600 ${ca}/ca.key.pem /home/alice/.local/share/yerd/",
        "install -d -o alice -g users /home/alice/sites /home/alice/sites/hello",
        "echo hello from yerd > /home/alice/sites/hello/index.html",
    )

    with subtest("the service starts for a normal user"):
        machine.succeed("loginctl enable-linger alice")
        machine.wait_until_succeeds(alice("yerd ping"), timeout=60)
        machine.succeed(alice("systemctl --user is-active yerd"))

    with subtest("the daemon has ports 80 and 443"):
        machine.wait_for_open_port(80)
        machine.wait_for_open_port(443)

    with subtest("systemd-resolved sends only .test to Yerd"):
        machine.succeed("resolvectl query hello.test | grep -F 127.0.0.1")
        machine.fail("timeout 5 resolvectl query hello.example")

    with subtest("Yerd accepts what the system supplies"):
        status = machine.succeed(alice("yerd status"))
        print(status)
        assert "trusted: yes" in status, "the CA is not trusted"
        assert "installed: yes" in status, "the resolver is not installed"
        elevate = machine.succeed("env SUDO_UID=1000 yerd elevate")
        print(elevate)
        provided = elevate.count("already provided by the system configuration")
        assert provided == 3, f"{provided} of 3 settings are provided by the system"

    with subtest("the system trusts the certificate of a site"):
        machine.succeed(alice("yerd park /home/alice/sites"), alice("yerd secure hello"))
        print(machine.succeed("curl -sSi --max-time 20 https://hello.test/ | tee /dev/stderr | grep -i \"^server: yerd\""))

    with subtest("the commands of Yerd are on the PATH"):
        path = machine.succeed("su - alice -c 'echo $PATH'")
        assert "/home/alice/.local/share/yerd/bin" in path, path
  '';
}
