{ lib, pkgs, ... }:
{
  name = "crowdsec-simple";
  meta.maintainers = with lib.maintainers; [ tornax ];

  nodes =
    let
      hub-addr = "127.0.0.1:49200";
      branch = "nixos-test";

      hub-dir = pkgs.stdenv.mkDerivation {
        pname = "crowdsec-hub-index";
        version = "0";
        src = pkgs.fetchurl {
          # Commit from the `master` branch
          url = "https://raw.githubusercontent.com/crowdsecurity/hub/8eb7264d4f6cee34c99db40d1632d71d009cf2ad/.index.json";
          hash = "sha256-Th3xz71EYvmXns4S0Ay4Zp34CG/nNuy8sah1KLoF91A=";
        };
        dontUnpack = true;
        dontBuild = true;

        installPhase = ''
          mkdir -p $out
          cp $src $out/.index.json
        '';
      };
    in
    {
      crowdsec =
        { ... }:
        {
          services = {
            caddy = {
              enable = true;

              # serve local hub
              virtualHosts = {
                "http://${hub-addr}".extraConfig = ''
                  handle_path /${branch}/* {
                    root ${hub-dir}
                    file_server
                  }
                '';
              };
            };

            crowdsec = {
              enable = true;
              settings.config.cscli = {
                hub_branch = branch;
                __hub_url_template__ = "http://${hub-addr}/%s/%s";
              };
            };
          };
        };
    };

  testScript = ''
    crowdsec.start()
    crowdsec.wait_for_unit("multi-user.target")

    # crowdsec should simply work...
    crowdsec.succeed("pgrep --exact crowdsec")
  '';

  interactive.sshBackdoor.enable = true;
}
