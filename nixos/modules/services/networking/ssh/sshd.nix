{
  config,
  lib,
  pkgs,
  ...
}:
let

  # The splicing information needed for nativeBuildInputs isn't available
  # on the derivations likely to be used as `cfg.package`.
  # This middle-ground solution ensures *an* sshd can do their basic validation
  # on the configuration.
  validationPackage =
    if pkgs.stdenv.buildPlatform == pkgs.stdenv.hostPlatform then
      cfg.package
    else
      pkgs.buildPackages.openssh;

  # dont use the "=" operator
  settingsFormat =
    let
      # reports boolean as yes / no
      mkValueString =
        v:
        if lib.isInt v then
          toString v
        else if lib.isString v then
          v
        else if lib.isPath v then
          v
        else if true == v then
          "yes"
        else if false == v then
          "no"
        else
          throw "unsupported type ${builtins.typeOf v}: ${(lib.generators.toPretty { }) v}";

      base = pkgs.formats.keyValue {
        mkKeyValue = lib.generators.mkKeyValueDefault { inherit mkValueString; } " ";
      };
      # OpenSSH is very inconsistent with options that can take multiple values.
      # For some of them, they can simply appear multiple times and are appended, for others the
      # values must be separated by whitespace or even commas.
      # Consult either sshd_config(5) or, as last resort, the OpehSSH source for parsing
      # the options at servconf.c:process_server_config_line_depth() to determine the right "mode"
      # for each. But fortunately this fact is documented for most of them in the manpage.
      commaSeparated = [
        "Ciphers"
        "KexAlgorithms"
        "Macs"
      ];
      spaceSeparated = [
        "AcceptEnv"
        "AuthorizedKeysFile"
        "AllowGroups"
        "AllowUsers"
        "DenyGroups"
        "DenyUsers"
      ];
    in
    {
      inherit (base) type;
      generate =
        name: value:
        let
          transformedValue = lib.mapAttrs (
            key: val:
            if lib.isList val then
              if lib.elem key commaSeparated then
                lib.concatStringsSep "," val
              else if lib.elem key spaceSeparated then
                lib.concatStringsSep " " val
              else
                throw "list value for unknown key ${key}: ${(lib.generators.toPretty { }) val}"
            else
              val
          ) value;
        in
        base.generate name transformedValue;
    };

  configFile = settingsFormat.generate "sshd.conf-settings" (
    lib.filterAttrs (n: v: v != null) cfg.settings
  );
  sshconf = pkgs.runCommand "sshd.conf-final" { } ''
    cat ${configFile} - >$out <<EOL
    ${cfg.extraConfig}
    EOL
  '';

  cfg = config.services.openssh;
  cfgc = config.programs.ssh;

  nssModulesPath = config.system.nssModules.path;

  userOptions = {

    options.openssh.authorizedKeys = {
      keys = lib.mkOption {
        type = lib.types.listOf lib.types.singleLineStr;
        default = [ ];
        description = ''
          A list of verbatim OpenSSH public keys that should be added to the
          user's authorized keys. The keys are added to a file that the SSH
          daemon reads in addition to the the user's authorized_keys file.
          You can combine the `keys` and
          `keyFiles` options.
          Warning: If you are using `NixOps` then don't use this
          option since it will replace the key required for deployment via ssh.
        '';
        example = [
          "ssh-rsa AAAAB3NzaC1yc2etc/etc/etcjwrsh8e596z6J0l7 example@host"
          "ssh-ed25519 AAAAC3NzaCetcetera/etceteraJZMfk3QPfQ foo@bar"
        ];
      };

      keyFiles = lib.mkOption {
        type = lib.types.listOf lib.types.path;
        default = [ ];
        description = ''
          A list of files each containing one OpenSSH public key that should be
          added to the user's authorized keys. The contents of the files are
          read at build time and added to a file that the SSH daemon reads in
          addition to the the user's authorized_keys file. You can combine the
          `keyFiles` and `keys` options.
        '';
      };
    };

    options.openssh.authorizedPrincipals = lib.mkOption {
      type = with lib.types; listOf lib.types.singleLineStr;
      default = [ ];
      description = ''
        A list of verbatim principal names that should be added to the user's
        authorized principals.
      '';
      example = [
        "example@host"
        "foo@bar"
      ];
    };

  };

  authKeysFiles =
    let
      mkAuthKeyFile =
        u:
        lib.nameValuePair "ssh/authorized_keys.d/${u.name}" {
          mode = "0444";
          source = pkgs.writeText "${u.name}-authorized_keys" ''
            ${lib.concatStringsSep "\n" u.openssh.authorizedKeys.keys}
            ${lib.concatMapStrings (f: lib.readFile f + "\n") u.openssh.authorizedKeys.keyFiles}
          '';
        };
      usersWithKeys = lib.attrValues (
        lib.flip lib.filterAttrs config.users.users (
          n: u:
          lib.length u.openssh.authorizedKeys.keys != 0 || lib.length u.openssh.authorizedKeys.keyFiles != 0
        )
      );
    in
    lib.listToAttrs (map mkAuthKeyFile usersWithKeys);

  authPrincipalsFiles =
    let
      mkAuthPrincipalsFile =
        u:
        lib.nameValuePair "ssh/authorized_principals.d/${u.name}" {
          mode = "0444";
          text = lib.concatStringsSep "\n" u.openssh.authorizedPrincipals;
        };
      usersWithPrincipals = lib.attrValues (
        lib.flip lib.filterAttrs config.users.users (n: u: lib.length u.openssh.authorizedPrincipals != 0)
      );
    in
    lib.listToAttrs (map mkAuthPrincipalsFile usersWithPrincipals);

in

{
  imports = [
    (lib.mkAliasOptionModule [ "services" "sshd" "enable" ] [ "services" "openssh" "enable" ])
    (lib.mkAliasOptionModule [ "services" "openssh" "knownHosts" ] [ "programs" "ssh" "knownHosts" ])
    (lib.mkRenamedOptionModule
      [ "services" "openssh" "challengeResponseAuthentication" ]
      [ "services" "openssh" "kbdInteractiveAuthentication" ]
    )

    (lib.mkRenamedOptionModule
      [ "services" "openssh" "kbdInteractiveAuthentication" ]
      [ "services" "openssh" "settings" "KbdInteractiveAuthentication" ]
    )
    (lib.mkRenamedOptionModule
      [ "services" "openssh" "passwordAuthentication" ]
      [ "services" "openssh" "settings" "PasswordAuthentication" ]
    )
    (lib.mkRenamedOptionModule
      [ "services" "openssh" "useDns" ]
      [ "services" "openssh" "settings" "UseDns" ]
    )
    (lib.mkRenamedOptionModule
      [ "services" "openssh" "permitRootLogin" ]
      [ "services" "openssh" "settings" "PermitRootLogin" ]
    )
    (lib.mkRenamedOptionModule
      [ "services" "openssh" "logLevel" ]
      [ "services" "openssh" "settings" "LogLevel" ]
    )
    (lib.mkRenamedOptionModule
      [ "services" "openssh" "macs" ]
      [ "services" "openssh" "settings" "Macs" ]
    )
    (lib.mkRenamedOptionModule
      [ "services" "openssh" "ciphers" ]
      [ "services" "openssh" "settings" "Ciphers" ]
    )
    (lib.mkRenamedOptionModule
      [ "services" "openssh" "kexAlgorithms" ]
      [ "services" "openssh" "settings" "KexAlgorithms" ]
    )
    (lib.mkRenamedOptionModule
      [ "services" "openssh" "gatewayPorts" ]
      [ "services" "openssh" "settings" "GatewayPorts" ]
    )
    (lib.mkRenamedOptionModule
      [ "services" "openssh" "forwardX11" ]
      [ "services" "openssh" "settings" "X11Forwarding" ]
    )
    (lib.mkRemovedOptionModule [
      "services"
      "openssh"
      "banner"
    ] "Use services.openssh.settings.Banner instead.")
    (lib.mkRenamedOptionModule
      [ "services" "openssh" "moduliFile" ]
      [ "services" "openssh" "settings" "ModuliFile" ]
    )
  ];

  ###### interface

  options = {

    services.openssh = {

      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = ''
          Whether to enable the OpenSSH secure shell daemon, which
          allows secure remote logins.
        '';
      };

      package = lib.mkOption {
        type = lib.types.package;
        default = config.programs.ssh.package;
        defaultText = lib.literalExpression "programs.ssh.package";
        description = "OpenSSH package to use for sshd.";
      };

      startWhenNeeded = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = ''
          If set, {command}`sshd` is socket-activated; that
          is, instead of having it permanently running as a daemon,
          systemd will start an instance for each incoming connection.
        '';
      };

      allowSFTP = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = ''
          Whether to enable the SFTP subsystem in the SSH daemon.  This
          enables the use of commands such as {command}`sftp` and
          {command}`sshfs`.
        '';
      };

      sftpServerExecutable = lib.mkOption {
        type = lib.types.str;
        example = "internal-sftp";
        description = ''
          The sftp server executable.  Can be a path or "internal-sftp" to use
          the sftp server built into the sshd binary.
        '';
      };

      sftpFlags = lib.mkOption {
        type = with lib.types; listOf str;
        default = [ ];
        example = [
          "-f AUTHPRIV"
          "-l INFO"
        ];
        description = ''
          Commandline flags to add to sftp-server.
        '';
      };

      ports = lib.mkOption {
        type = lib.types.listOf lib.types.port;
        default = [ 22 ];
        description = ''
          Specifies on which ports the SSH daemon listens.
        '';
      };

      openFirewall = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = ''
          Whether to automatically open the specified ports in the firewall.
        '';
      };

      listenAddresses = lib.mkOption {
        type =
          with lib.types;
          listOf (submodule {
            options = {
              addr = lib.mkOption {
                type = lib.types.nullOr lib.types.str;
                default = null;
                description = ''
                  Host, IPv4 or IPv6 address to listen to.
                '';
              };
              port = lib.mkOption {
                type = lib.types.nullOr lib.types.port;
                default = null;
                description = ''
                  Port to listen to.
                '';
              };
            };
          });
        default = [ ];
        example = [
          {
            addr = "192.168.3.1";
            port = 22;
          }
          {
            addr = "0.0.0.0";
            port = 64022;
          }
        ];
        description = ''
          List of addresses and ports to listen on (ListenAddress directive
          in config). If port is not specified for address sshd will listen
          on all ports specified by `ports` option.
          NOTE: this will override default listening on all local addresses and port 22.
          NOTE: setting this option won't automatically enable given ports
          in firewall configuration.
          NOTE: If the IP address is not available at boot time, the following has
          to be added to make sure sshd will wait for dhcp configuration:
          ```nix
          systemd.services.sshd = {
            wants = [ "network-online.target" ];
            after = [ "network-online.target" ];
          };
          ```
          See the following issue for details: <https://github.com/NixOS/nixpkgs/issues/105570>
        '';
      };

      hostKeys = lib.mkOption {
        type = lib.types.listOf lib.types.attrs;
        default = [
          {
            type = "rsa";
            bits = 4096;
            path = "/etc/ssh/ssh_host_rsa_key";
          }
          {
            type = "ed25519";
            path = "/etc/ssh/ssh_host_ed25519_key";
          }
          {
            type = "mldsa44-ed25519";
            path = "/etc/ssh/ssh_host_mldsa44_ed25519_key";
          }
          {
            type = "ecdsa";
            bits = 384;
            path = "/etc/ssh/ssh_host_ecdsa_nistp384_key";
          }
        ];
        example = [
          {
            type = "rsa";
            bits = 4096;
            path = "/etc/ssh/ssh_host_rsa_key";
            openSSHFormat = true;
          }
          {
            type = "ed25519";
            path = "/etc/ssh/ssh_host_ed25519_key";
            comment = "key comment";
          }
        ];
        description = ''
          NixOS can automatically generate SSH host keys.  This option
          specifies the path, type and size of each key.  See
          {manpage}`ssh-keygen(1)` for supported types
          and sizes.
        '';
      };

      generateHostKeys = lib.mkOption {
        type = lib.types.bool;
        default = config.services.openssh.enable;
        defaultText = lib.literalExpression "services.openssh.enable";
        description = ''
          Whether to generate SSH host keys.

          This can be enabled explicitly if you want to generate host keys but
          don't want to enable the SSH daemon.
        '';
        example = true;
      };

      enableRecommendedAlgorithms = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = ''
          Use algorithms curated and recommended by NixOS.

          Set to false to use upstream's default algorithms.
        '';
      };

      authorizedKeysFiles = lib.mkOption {
        type = lib.types.listOf lib.types.str;
        default = [ ];
        description = ''
          Specify the rules for which files to read on the host.

          This is an advanced option. If you're looking to configure user
          keys, you can generally use [](#opt-users.users._name_.openssh.authorizedKeys.keys)
          or [](#opt-users.users._name_.openssh.authorizedKeys.keyFiles).

          These are paths relative to the host root file system or home
          directories and they are subject to certain token expansion rules.
          See AuthorizedKeysFile in man sshd_config for details.
        '';
      };

      authorizedKeysInHomedir = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = ''
          Enables the use of the `~/.ssh/authorized_keys` file.

          Otherwise, the only files trusted by default are those in `/etc/ssh/authorized_keys.d`,
          *i.e.* SSH keys from [](#opt-users.users._name_.openssh.authorizedKeys.keys).
        '';
      };

      authorizedKeysCommand = lib.mkOption {
        type = lib.types.str;
        default = "none";
        description = ''
          Specifies a program to be used to look up the user's public
          keys. The program must be owned by root, not writable by group
          or others and specified by an absolute path.
        '';
      };

      authorizedKeysCommandUser = lib.mkOption {
        type = lib.types.str;
        default = "nobody";
        description = ''
          Specifies the user under whose account the AuthorizedKeysCommand
          is run. It is recommended to use a dedicated user that has no
          other role on the host than running authorized keys commands.
        '';
      };

      settings = lib.mkOption {
        description = "Configuration for `sshd_config(5)`.";
        default = { };
        example = lib.literalExpression ''
          {
            UseDns = true;
            PasswordAuthentication = false;
          }
        '';
        type = lib.types.submodule (
          { name, ... }:
          {
            freeformType = settingsFormat.type;
            options = {
              AcceptEnv = lib.mkOption {
                type = lib.types.nullOr (lib.types.listOf lib.types.str);
                default = null;
                description = ''
                  Specifies what environment variables sent by the client will be copied into the session's
                  environment. The TERM environment variable is always accepted whenever the client requests
                  a pseudo-terminal as it is required by the protocol.
                '';
              };
              AuthorizedPrincipalsFile = lib.mkOption {
                type = lib.types.nullOr lib.types.str;
                default = "none"; # upstream default
                description = ''
                  Specifies a file that lists principal names that are accepted for certificate authentication. The default
                  is `"none"`, i.e. not to use a principals file.
                '';
              };
              LogLevel = lib.mkOption {
                type = lib.types.nullOr (
                  lib.types.enum [
                    "QUIET"
                    "FATAL"
                    "ERROR"
                    "INFO"
                    "VERBOSE"
                    "DEBUG"
                    "DEBUG1"
                    "DEBUG2"
                    "DEBUG3"
                  ]
                );
                default = "INFO"; # upstream default
                description = ''
                  Gives the verbosity level that is used when logging messages from {manpage}`sshd(8)`. Logging with a DEBUG level
                  violates the privacy of users and is not recommended.
                '';
              };
              UsePAM = lib.mkEnableOption "PAM authentication" // {
                default = true;
                type = lib.types.nullOr lib.types.bool;
              };
              UseDns = lib.mkOption {
                type = lib.types.nullOr lib.types.bool;
                default = false;
                description = ''
                  Specifies whether {manpage}`sshd(8)` should look up the remote host name, and to check that the resolved host name for
                  the remote IP address maps back to the very same IP address.
                  If this option is set to no (the default) then only addresses and not host names may be used in
                  ~/.ssh/authorized_keys from and sshd_config Match Host directives.
                '';
              };
              X11Forwarding = lib.mkOption {
                type = lib.types.nullOr lib.types.bool;
                default = false;
                description = ''
                  Whether to allow X11 connections to be forwarded.
                '';
              };
              PasswordAuthentication = lib.mkOption {
                type = lib.types.nullOr lib.types.bool;
                default = true;
                description = ''
                  Specifies whether password authentication is allowed.

                  ::: {.warning}
                  Setting this to `false` also removes `pam_unix.so` from the
                  generated `sshd` PAM service.

                  Re-enabling password authentication for specific clients via
                  a `Match` block in {option}`services.openssh.extraConfig` does
                  not restore `pam_unix.so`. PAM rejects every attempt regardless
                  of correctness. Set {option}`security.pam.services.sshd.unixAuth`
                  to `true` explicitly to fix this.
                  :::
                '';
              };
              PermitRootLogin = lib.mkOption {
                default = "prohibit-password";
                type = lib.types.nullOr (
                  lib.types.enum [
                    "yes"
                    "without-password"
                    "prohibit-password"
                    "forced-commands-only"
                    "no"
                  ]
                );
                description = ''
                  Whether the root user can login using ssh.
                '';
              };
              KbdInteractiveAuthentication = lib.mkOption {
                type = lib.types.nullOr lib.types.bool;
                default = true;
                description = ''
                  Specifies whether keyboard-interactive authentication is allowed.
                '';
              };
              GatewayPorts = lib.mkOption {
                type = lib.types.nullOr lib.types.str;
                default = "no";
                description = ''
                  Specifies whether remote hosts are allowed to connect to
                  ports forwarded for the client.  See
                  {manpage}`sshd_config(5)`.
                '';
              };
              KexAlgorithms = lib.mkOption {
                type = lib.types.nullOr (lib.types.listOf lib.types.str);
                default =
                  if config.services.openssh.enableRecommendedAlgorithms then
                    [
                      "mlkem768x25519-sha256"
                      "sntrup761x25519-sha512"
                      "sntrup761x25519-sha512@openssh.com"
                      "curve25519-sha256"
                      "curve25519-sha256@libssh.org"
                      "diffie-hellman-group-exchange-sha256"
                    ]
                  else
                    null;
                defaultText = ''
                  if config.services.openssh.enableRecommendedAlgorithms then
                    [
                      "mlkem768x25519-sha256"
                      "sntrup761x25519-sha512"
                      "sntrup761x25519-sha512@openssh.com"
                      "curve25519-sha256"
                      "curve25519-sha256@libssh.org"
                      "diffie-hellman-group-exchange-sha256"
                    ]
                  else
                    null;
                '';
                description = ''
                  Allowed key exchange algorithms

                  Defaults to a curated set of algorithms.
                  Set enableRecommendedAlgorithms to false to use upstream's defaults.
                '';
              };
              Macs = lib.mkOption {
                type = lib.types.nullOr (lib.types.listOf lib.types.str);
                default =
                  if config.services.openssh.enableRecommendedAlgorithms then
                    [
                      "hmac-sha2-512-etm@openssh.com"
                      "hmac-sha2-256-etm@openssh.com"
                      "umac-128-etm@openssh.com"
                    ]
                  else
                    null;
                defaultText = ''
                  if config.services.openssh.enableRecommendedAlgorithms then
                    [
                      "hmac-sha2-512-etm@openssh.com"
                      "hmac-sha2-256-etm@openssh.com"
                      "umac-128-etm@openssh.com"
                    ]
                  else
                    null;
                '';
                description = ''
                  Allowed MACs

                  Defaults to a curated set of algorithms.
                  Set enableRecommendedAlgorithms to false to use upstream's defaults.
                '';
              };
              StrictModes = lib.mkOption {
                type = lib.types.nullOr (lib.types.bool);
                default = true;
                description = ''
                  Whether sshd should check file modes and ownership of directories
                '';
              };
              Ciphers = lib.mkOption {
                type = lib.types.nullOr (lib.types.listOf lib.types.str);
                default =
                  if config.services.openssh.enableRecommendedAlgorithms then
                    [
                      "chacha20-poly1305@openssh.com"
                      "aes256-gcm@openssh.com"
                      "aes128-gcm@openssh.com"
                      "aes256-ctr"
                      "aes192-ctr"
                      "aes128-ctr"
                    ]
                  else
                    null;
                defaultText = ''
                  if config.services.openssh.enableRecommendedAlgorithms then
                    [
                      "chacha20-poly1305@openssh.com"
                      "aes256-gcm@openssh.com"
                      "aes128-gcm@openssh.com"
                      "aes256-ctr"
                      "aes192-ctr"
                      "aes128-ctr"
                    ]
                  else
                    null;
                '';
                description = ''
                  Allowed ciphers

                  Defaults to a curated set of algorithms.
                  Set enableRecommendedAlgorithms to false to use upstream's defaults.
                '';
              };
              AllowUsers = lib.mkOption {
                type = with lib.types; nullOr (listOf str);
                default = null;
                description = ''
                  If specified, login is allowed only for the listed users.
                  See {manpage}`sshd_config(5)` for details.
                '';
              };
              DenyUsers = lib.mkOption {
                type = with lib.types; nullOr (listOf str);
                default = null;
                description = ''
                  If specified, login is denied for all listed users. Takes
                  precedence over [](#opt-services.openssh.settings.AllowUsers).
                  See {manpage}`sshd_config(5)` for details.
                '';
              };
              AllowGroups = lib.mkOption {
                type = with lib.types; nullOr (listOf str);
                default = null;
                description = ''
                  If specified, login is allowed only for users part of the
                  listed groups.
                  See {manpage}`sshd_config(5)` for details.
                '';
              };
              DenyGroups = lib.mkOption {
                type = with lib.types; nullOr (listOf str);
                default = null;
                description = ''
                  If specified, login is denied for all users part of the listed
                  groups. Takes precedence over
                  [](#opt-services.openssh.settings.AllowGroups). See
                  {manpage}`sshd_config(5)` for details.
                '';
              };
              # Disabled by default, since pam_motd handles this.
              PrintMotd = lib.mkEnableOption "printing /etc/motd when a user logs in interactively" // {
                type = lib.types.nullOr lib.types.bool;
              };
              Banner = lib.mkOption {
                type = lib.types.nullOr lib.types.path;
                default = null;
                description = ''
                  The file whose contents are sent to the remote user before authentication.
                '';
                example = "/etc/ssh/banner";
              };
              ModuliFile = lib.mkOption {
                type = lib.types.path;
                default = "${config.services.openssh.package}/etc/ssh/moduli";
                defaultText = lib.literalExpression ''"''${config.services.openssh.package}/etc/ssh/moduli"'';
                description = ''
                  Specifies the {manpage}`moduli(5)` file to use for Diffie-Hellman key exchange.
                '';
              };
            };
          }
        );
      };

      extraConfig = lib.mkOption {
        type = lib.types.lines;
        default = "";
        description = "Verbatim contents of {file}`sshd_config`.";
      };

    };

    users.users = lib.mkOption {
      type = with lib.types; attrsOf (submodule userOptions);
    };

  };

  ###### implementation

  config = lib.mkMerge [
    (lib.mkIf cfg.enable {

      users.users.sshd = {
        isSystemUser = true;
        group = "sshd";
        description = "SSH privilege separation user";
      };
      users.groups.sshd = { };

      services.openssh.sftpServerExecutable = lib.mkDefault "${cfg.package}/libexec/sftp-server";

      environment.etc =
        authKeysFiles
        // authPrincipalsFiles
        // {
          "ssh/sshd_config".source = sshconf;
        };

      systemd.tmpfiles.settings."ssh-root-provision" = {
        "/root"."d-" = {
          user = "root";
          group = ":root";
          mode = ":700";
        };
        "/root/.ssh"."d-" = {
          user = "root";
          group = ":root";
          mode = ":700";
        };
        "/root/.ssh/authorized_keys"."f^" = {
          user = "root";
          group = ":root";
          mode = ":600";
          argument = "ssh.authorized_keys.root";
        };
      };

      systemd = {
        generatorPath = [ cfg.package ];

        sockets.sshd = lib.mkIf cfg.startWhenNeeded {
          description = "SSH Socket";
          wantedBy = [ "sockets.target" ];
          socketConfig.ListenStream =
            if cfg.listenAddresses != [ ] then
              lib.concatMap (
                { addr, port }:
                if port != null then [ "${addr}:${toString port}" ] else map (p: "${addr}:${toString p}") cfg.ports
              ) cfg.listenAddresses
            else
              cfg.ports;
          socketConfig.Accept = true;
          # Prevent brute-force attacks from shutting down socket
          socketConfig.TriggerLimitIntervalSec = 0;
        };

        services."sshd@" = {
          description = "SSH per-connection Daemon";
          after = [
            "network.target"
            "sshd-keygen.service"
          ];
          wants = lib.mkIf cfg.generateHostKeys [ "sshd-keygen.service" ];
          stopIfChanged = false;
          path = [ cfg.package ];
          environment.LD_LIBRARY_PATH = nssModulesPath;

          serviceConfig = {
            ExecStart = lib.concatStringsSep " " [
              "-${lib.getExe' cfg.package "sshd"}"
              "-i"
              "-D"
              "-f /etc/ssh/sshd_config"
            ];
            KillMode = "process";
            StandardInput = "socket";
            StandardError = "journal";
          };
        };

        services.sshd = lib.mkIf (!cfg.startWhenNeeded) {
          description = "SSH Daemon";
          wantedBy = [ "multi-user.target" ];
          after = [
            "network.target"
            "sshd-keygen.service"
          ];
          wants = lib.mkIf cfg.generateHostKeys [ "sshd-keygen.service" ];
          stopIfChanged = false;
          path = [ cfg.package ];
          environment.LD_LIBRARY_PATH = nssModulesPath;

          restartTriggers = [ config.environment.etc."ssh/sshd_config".source ];

          serviceConfig = {
            Type = "notify-reload";
            Restart = "always";
            ExecStart = lib.concatStringsSep " " [
              (lib.getExe' cfg.package "sshd")
              "-D"
              "-f"
              "/etc/ssh/sshd_config"
            ];
            KillMode = "process";
          };
        };
      };

      networking.firewall.allowedTCPPorts = lib.optionals cfg.openFirewall cfg.ports;

      security.pam.services.sshd = lib.mkIf (cfg.settings.UsePAM == true) {
        startSession = true;
        showMotd = true;
        unixAuth = if cfg.settings.PasswordAuthentication == true then true else false;
      };

      # These values are merged with the ones defined externally, see:
      # https://github.com/NixOS/nixpkgs/pull/10155
      # https://github.com/NixOS/nixpkgs/pull/41745
      services.openssh.authorizedKeysFiles =
        lib.optional cfg.authorizedKeysInHomedir "%h/.ssh/authorized_keys"
        ++ [ "/etc/ssh/authorized_keys.d/%u" ];

      services.openssh.settings.AuthorizedPrincipalsFile = lib.mkIf (
        authPrincipalsFiles != { }
      ) "/etc/ssh/authorized_principals.d/%u";

      services.openssh.extraConfig = lib.mkOrder 0 (
        lib.concatStringsSep "\n" (
          [
            "AddressFamily ${if config.networking.enableIPv6 then "any" else "inet"}"
          ]
          ++ lib.map (port: "Port ${toString port}") cfg.ports
          ++ lib.map (
            { port, addr, ... }:
            "ListenAddress ${addr}${lib.optionalString (port != null) (":" + toString port)}"
          ) cfg.listenAddresses
          ++ lib.optional cfgc.setXAuthLocation "XAuthLocation ${lib.getExe pkgs.xauth}"
          ++ lib.optional cfg.allowSFTP "Subsystem sftp ${cfg.sftpServerExecutable} ${lib.concatStringsSep " " cfg.sftpFlags}"
          ++ [
            "AuthorizedKeysFile ${toString cfg.authorizedKeysFiles}"
          ]
          ++ lib.optional (cfg.authorizedKeysCommand != "none") ''
            AuthorizedKeysCommand ${cfg.authorizedKeysCommand}
            AuthorizedKeysCommandUser ${cfg.authorizedKeysCommandUser}
          ''
          ++ lib.map (k: "HostKey ${k.path}") cfg.hostKeys
        )
      );

      system.checks = [
        (pkgs.runCommand "check-sshd-config"
          {
            nativeBuildInputs = [ validationPackage.out ];
          }
          ''
            ${lib.concatMapStringsSep "\n" (
              lport: "sshd -G -T -C lport=${toString lport} -f ${sshconf} > /dev/null"
            ) cfg.ports}
            ${lib.concatMapStringsSep "\n" (
              la:
              lib.concatMapStringsSep "\n" (
                port:
                "sshd -G -T -C ${lib.escapeShellArg "laddr=${la.addr},lport=${toString port}"} -f ${sshconf} > /dev/null"
              ) (if la.port != null then [ la.port ] else cfg.ports)
            ) cfg.listenAddresses}
            touch $out
          ''
        )
      ];

      assertions = [
        {
          assertion = if cfg.settings.X11Forwarding then cfgc.setXAuthLocation else true;
          message = "cannot enable X11 forwarding without setting xauth location";
        }
        {
          assertion =
            (builtins.match "(.*\n)?(\t )*[Kk][Ee][Rr][Bb][Ee][Rr][Oo][Ss][Aa][Uu][Tt][Hh][Ee][Nn][Tt][Ii][Cc][Aa][Tt][Ii][Oo][Nn][ |\t|=|\"]+yes.*" "${configFile}\n${cfg.extraConfig}")
            != null
            -> cfgc.package.withKerberos;
          message = "cannot enable Kerberos authentication without using a package with Kerberos support";
        }
        {
          assertion =
            (builtins.match "(.*\n)?(\t )*[Gg][Ss][Ss][Aa][Pp][Ii][Aa][Uu][Tt][Hh][Ee][Nn][Tt][Ii][Cc][Aa][Tt][Ii][Oo][Nn][ |\t|=|\"]+yes.*" "${configFile}\n${cfg.extraConfig}")
            != null
            -> cfgc.package.withKerberos;
          message = "cannot enable GSSAPI authentication without using a package with Kerberos support";
        }
        (
          let
            duplicates =
              # Filter out the groups with more than 1 element
              lib.filter (l: lib.length l > 1) (
                # Grab the groups, we don't care about the group identifiers
                lib.attrValues (
                  # Group the settings that are the same in lower case
                  lib.groupBy lib.strings.toLower (lib.attrNames cfg.settings)
                )
              );
            formattedDuplicates = lib.concatMapStringsSep ", " (
              dupl: "(${lib.concatStringsSep ", " dupl})"
            ) duplicates;
          in
          {
            assertion = lib.length duplicates == 0;
            message = "Duplicate sshd config key; does your capitalization match the option's? Duplicate keys: ${formattedDuplicates}";
          }
        )
      ]
      ++ lib.forEach cfg.listenAddresses (
        { addr, ... }:
        {
          assertion = addr != null;
          message = "addr must be specified in each listenAddresses entry";
        }
      );
    })

    (lib.mkIf cfg.generateHostKeys {
      systemd.services.sshd-keygen = {
        description = "SSH Host Keys Generation";
        wantedBy = [ "multi-user.target" ];
        unitConfig = {
          ConditionFileNotEmpty = map (k: "|!${k.path}") cfg.hostKeys;
        };
        serviceConfig = {
          Type = "oneshot";
        };
        path = [ cfg.package ];
        script = lib.flip lib.concatMapStrings cfg.hostKeys (k: ''
          if ! [ -s "${k.path}" ]; then
              if ! [ -h "${k.path}" ]; then
                  rm -f "${k.path}"
              fi
              mkdir -p "$(dirname '${k.path}')"
              chmod 0755 "$(dirname '${k.path}')"
              ssh-keygen \
                -t "${k.type}" \
                ${lib.optionalString (k ? bits) "-b ${toString k.bits}"} \
                ${lib.optionalString (k ? comment) "-C '${k.comment}'"} \
                ${lib.optionalString (k ? openSSHFormat && k.openSSHFormat) "-o"} \
                -f "${k.path}" \
                -N ""
          fi
        '');
      };
    })
  ];

}
