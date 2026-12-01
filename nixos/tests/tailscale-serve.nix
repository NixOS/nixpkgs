{ lib, pkgs, ... }:

let
  # Keep the real daemon and upstream units; control readiness via the CLI.
  tailscaleCli = pkgs.writeShellScriptBin "tailscale" ''
    case "$1 ''${2:-}" in
      "wait ")
        ${lib.getExe' pkgs.coreutils "touch"} /run/tailscale-wait-started
        while [[ ! -e /run/tailscale-ready ]]; do
          ${lib.getExe' pkgs.coreutils "sleep"} 0.1
        done
        ;;
      "serve set-config")
        ${lib.getExe' pkgs.coreutils "touch"} /run/tailscale-serve-called
        test -e /run/tailscale-ready
        ;;
      *)
        exit 1
        ;;
    esac
  '';
  waitUnit = "lib/systemd/system/tailscale-wait-online.service";
  tailscaleTestPackage = pkgs.symlinkJoin {
    name = "tailscale-serve-test-package";
    paths = [ pkgs.tailscale ];
    postBuild = ''
      rm "$out/bin/tailscale" "$out/${waitUnit}"
      ln -s "${lib.getExe tailscaleCli}" "$out/bin/tailscale"
      substitute "${pkgs.tailscale}/${waitUnit}" "$out/${waitUnit}" \
        --replace-fail "${lib.getExe pkgs.tailscale}" "${lib.getExe tailscaleCli}"
    '';
    meta.mainProgram = "tailscale";
  };
in
{
  name = "tailscale-serve";

  nodes.machine = {
    services.tailscale = {
      enable = true;
      package = tailscaleTestPackage;
      disableUpstreamLogging = true;
      serve.enable = true;
      serve.services.test.endpoints."tcp:80" = "http://127.0.0.1:8080";
    };

    systemd.services.tailscale-wait-online.serviceConfig.TimeoutStartSec = "20s";
  };

  testScript = ''
    from datetime import timedelta

    timeout = timedelta(minutes=1)

    with subtest("Serve waits for readiness at boot"):
        machine.wait_until_succeeds(
            "test -e /run/tailscale-wait-started || test -e /run/tailscale-serve-called",
            timeout=timeout,
        )
        machine.succeed("test ! -e /run/tailscale-serve-called")
        machine.succeed("touch /run/tailscale-ready")
        machine.wait_for_unit("tailscale-serve.service", timeout=timeout)
        machine.succeed("test -e /run/tailscale-serve-called")

    with subtest("After a daemon restart, Serve does not run if readiness times out"):
        machine.succeed("rm /run/tailscale-{ready,wait-started,serve-called}")
        machine.succeed("systemctl restart --no-block tailscaled.service")
        machine.wait_until_succeeds("test -e /run/tailscale-wait-started", timeout=timeout)
        machine.wait_until_succeeds(
            "test \"$(systemctl show -P Result tailscale-wait-online.service)\" = timeout",
            timeout=timeout,
        )
        machine.fail("systemctl is-active --quiet tailscale-serve.service")
        machine.succeed("test ! -e /run/tailscale-serve-called")
  '';
}
