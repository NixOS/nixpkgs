{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.programs.yerd;
in
{
  meta.maintainers = with lib.maintainers; [ kylekanderson ];

  options.programs.yerd = {
    enable = lib.mkEnableOption "" // {
      description = ''
        Whether to enable Yerd, a local PHP development environment that serves
        projects on `.test` domains.

        This replaces {command}`yerd elevate`, which writes to paths that NixOS
        manages. It has these effects on the whole system:

        - All users can listen on port 80 and higher, because the daemon runs
          without root rights
          ({option}`boot.kernel.sysctl."net.ipv4.ip_unprivileged_port_start"`).
        - {option}`services.resolved.enable` is set, and `systemd-resolved` sends
          names below {option}`programs.yerd.tld` to the daemon.
        - {option}`programs.nix-ld.enable` is set, because Yerd downloads prebuilt
          PHP, Node.js and database binaries.
        - {file}`~/.local/share/yerd/bin` is added to the `PATH` of each user.
      '';
    };

    package = lib.mkPackageOption pkgs "yerd" { };

    tld = lib.mkOption {
      type = lib.types.str;
      default = "test";
      example = "localdev";
      description = "Top-level domain of the sites. It must match `tld` in {file}`yerd.toml`.";
    };

    dnsPort = lib.mkOption {
      type = lib.types.port;
      default = 1053;
      description = "Port of Yerd's DNS responder. It must match `dns_port` in {file}`yerd.toml`.";
    };

    caCertificate = lib.mkOption {
      type = lib.types.nullOr lib.types.path;
      default = null;
      example = lib.literalExpression "./yerd-ca.crt";
      description = ''
        Public certificate of the local certificate authority, which the system
        then trusts. The daemon creates it on its first start: copy
        {file}`~/.local/share/yerd/ca.cert.pem` into your configuration.

        ::: {.warning}
        Do not copy the private key, {file}`ca.key.pem`. All users can read the
        Nix store.
        :::
      '';
    };
  };

  config = lib.mkIf cfg.enable {
    environment.systemPackages = [ cfg.package ];
    # The commands that Yerd manages: php, composer and node.
    environment.extraInit = ''
      export PATH="$HOME/.local/share/yerd/bin:$PATH"
    '';

    programs.nix-ld.enable = true;

    boot.kernel.sysctl."net.ipv4.ip_unprivileged_port_start" = lib.mkDefault 80;

    services.resolved = {
      enable = true;
      # Yerd looks for this file name to report that the resolver is installed.
      dnsDelegates."yerd-${cfg.tld}".Delegate = {
        DNS = "127.0.0.1:${toString cfg.dnsPort}";
        Domains = [ "~${cfg.tld}" ];
      };
    };

    security.pki.certificateFiles = lib.optional (cfg.caCertificate != null) cfg.caCertificate;

    # The prebuilt PHP cannot create keys without this file.
    environment.etc."ssl/openssl.cnf".source = lib.mkDefault "${pkgs.openssl.out}/etc/ssl/openssl.cnf";

    systemd.user.services.yerd = {
      description = "Yerd local PHP development daemon";
      wantedBy = [ "default.target" ];
      unitConfig.ConditionUser = "!@system"; # not for the login screen
      environment = {
        # The php and node commands link to this path, so it must not change
        # when the package does.
        YERD_CLI = "/run/current-system/sw/bin/yerd";
        # Sites and tools run programs of the user. certutil adds the CA to the
        # browsers.
        PATH = lib.mkForce (
          lib.concatStringsSep ":" [
            (lib.makeBinPath [ pkgs.nssTools ])
            "%h/.local/share/yerd/bin"
            "/run/wrappers/bin"
            "/etc/profiles/per-user/%u/bin"
            "/run/current-system/sw/bin"
          ]
        );
      };
      serviceConfig = {
        ExecStart = "${lib.getExe' cfg.package "yerdd"} serve";
        Restart = "on-failure";
      };
    };
  };
}
