{
  config,
  lib,
  pkgs,
  ...
}:
with lib;
let
  cfg = config.services.bitwarden-directory-connector-cli;

  directory =
    {
      ldap = {
        type = 0;
        settings.directoryLdap = builtins.fromJSON cfg.ldap.finalJSON;
        secret = "ldap.password";
      };
      entra = {
        type = 1;
        settings.directoryEntra = cfg.entra;
        secret = "entra.key";
      };
    }
    .${cfg.directory};

  settings =
    organization:
    pkgs.writeText "bitwarden-directory-connector-cli-settings.json" (
      builtins.toJSON (directory.settings // { sync = builtins.fromJSON organization.sync.finalJSON; })
    );
in
{
  imports = [
    (mkRenamedOptionModule
      [ "services" "bitwarden-directory-connector-cli" "sync" ]
      [ "services" "bitwarden-directory-connector-cli" "organizations" "default" "sync" ]
    )
    (mkRenamedOptionModule
      [ "services" "bitwarden-directory-connector-cli" "secrets" "bitwarden" ]
      [ "services" "bitwarden-directory-connector-cli" "organizations" "default" "secrets" ]
    )
  ];

  options.services.bitwarden-directory-connector-cli = {
    enable = mkEnableOption "Bitwarden Directory Connector";

    package = mkPackageOption pkgs "bitwarden-directory-connector-cli" { };

    domain = mkOption {
      type = types.str;
      description = "The domain the Bitwarden/Vaultwarden is accessible on.";
      example = "https://vaultwarden.example.com";
    };

    user = mkOption {
      type = types.str;
      description = "User to run the program.";
      default = "bwdc";
    };

    interval = mkOption {
      type = types.str;
      default = "*:0,15,30,45";
      description = "The interval when to run the connector. This uses systemd's OnCalendar syntax.";
    };

    randomizedDelaySec = mkOption {
      type = types.str;
      default = "5m";
      description = "How far to spread out the start times of the organizations. This uses systemd's time span syntax.";
    };

    directory = mkOption {
      type = types.enum [
        "ldap"
        "entra"
      ];
      default = "ldap";
      description = "The type of directory to sync from.";
    };

    ldap = mkOption {
      description = ''
        Options to configure the LDAP connection.
        If you used the desktop application to test the configuration you can find the settings by searching for `ldap` in `~/.config/Bitwarden\ Directory\ Connector/data.json`.
      '';
      default = { };
      type = types.submodule (
        {
          config,
          options,
          ...
        }:
        {
          freeformType = types.attrsOf (pkgs.formats.json { }).type;

          config.finalJSON = builtins.toJSON (
            removeAttrs config (
              filter (x: x == "finalJSON" || !options.${x}.isDefined or false) (attrNames options)
            )
          );

          options = {
            finalJSON = mkOption {
              type = (pkgs.formats.json { }).type;
              internal = true;
              readOnly = true;
              visible = false;
            };

            ssl = mkOption {
              type = types.bool;
              default = false;
              description = "Whether to use TLS.";
            };
            startTls = mkOption {
              type = types.bool;
              default = false;
              description = "Whether to use STARTTLS.";
            };

            hostname = mkOption {
              type = types.str;
              description = "The host the LDAP is accessible on.";
              example = "ldap.example.com";
            };

            port = mkOption {
              type = types.port;
              default = 389;
              description = "Port LDAP is accessible on.";
            };

            ad = mkOption {
              type = types.bool;
              default = false;
              description = "Whether the LDAP Server is an Active Directory.";
            };

            pagedSearch = mkOption {
              type = types.bool;
              default = false;
              description = "Whether the LDAP server paginates search results.";
            };

            rootPath = mkOption {
              type = types.str;
              description = "Root path for LDAP.";
              example = "dc=example,dc=com";
            };

            username = mkOption {
              type = types.str;
              description = "The user to authenticate as.";
              example = "cn=admin,dc=example,dc=com";
            };
          };
        }
      );
    };

    entra = {
      tenant = mkOption {
        type = types.str;
        description = "The Entra ID tenant to sync from.";
        example = "example.onmicrosoft.com";
      };

      applicationId = mkOption {
        type = types.str;
        description = "Application (client) ID of the app registration to authenticate as.";
        example = "00000000-0000-0000-0000-000000000000";
      };

      identityAuthority = mkOption {
        type = types.enum [
          "login.microsoftonline.com"
          "login.microsoftonline.us"
        ];
        default = "login.microsoftonline.com";
        description = "The host to authenticate with.";
      };
    };

    organizations = mkOption {
      description = ''
        Bitwarden or Vaultwarden organizations to sync to.

        The connector skips the import if nothing changed in the directory. To force a full import, reset its saved state:

        ```sh
        systemctl clean --what=state bitwarden-directory-connector-cli-<name>.service
        ```
      '';
      default = { };
      type = types.attrsOf (
        types.submodule {
          options = {
            sync = mkOption {
              description = ''
                Options to configure what gets synced.
                If you used the desktop application to test the configuration you can find the settings by searching for `sync` in `~/.config/Bitwarden\ Directory\ Connector/data.json`.
              '';
              default = { };
              type = types.submodule (
                {
                  config,
                  options,
                  ...
                }:
                {
                  freeformType = types.attrsOf (pkgs.formats.json { }).type;

                  config.finalJSON = builtins.toJSON (
                    removeAttrs config (
                      filter (x: x == "finalJSON" || !options.${x}.isDefined or false) (attrNames options)
                    )
                  );

                  options = {
                    finalJSON = mkOption {
                      type = (pkgs.formats.json { }).type;
                      internal = true;
                      readOnly = true;
                      visible = false;
                    };

                    removeDisabled = mkOption {
                      type = types.bool;
                      default = true;
                      description = "Remove users whose accounts are disabled in the directory.";
                    };

                    overwriteExisting = mkOption {
                      type = types.bool;
                      default = false;
                      description = "Remove previously synced members that the directory no longer returns. If it returns no users, everyone except the owners is removed. See <https://bitwarden.com/help/user-group-filters/#overwriting-syncs> for more details.";
                    };

                    largeImport = mkOption {
                      type = types.bool;
                      default = false;
                      description = "Enable if you are syncing more than 2000 users/groups.";
                    };

                    memberAttribute = mkOption {
                      type = types.str;
                      description = "Attribute that lists members in a LDAP group.";
                      example = "uniqueMember";
                    };

                    creationDateAttribute = mkOption {
                      type = types.str;
                      description = "Attribute that lists a user's creation date.";
                      example = "whenCreated";
                    };

                    useEmailPrefixSuffix = mkOption {
                      type = types.bool;
                      default = false;
                      description = "If a user has no email address, combine a username prefix with a suffix value to form an email.";
                    };
                    emailPrefixAttribute = mkOption {
                      type = types.str;
                      description = "The attribute that contains the users username.";
                      example = "accountName";
                    };
                    emailSuffix = mkOption {
                      type = types.str;
                      description = "Suffix for the email, normally @example.com.";
                      example = "@example.com";
                    };

                    users = mkOption {
                      type = types.bool;
                      default = false;
                      description = "Sync users.";
                    };
                    userPath = mkOption {
                      type = types.str;
                      description = "User directory, relative to root.";
                      default = "ou=users";
                    };
                    userObjectClass = mkOption {
                      type = types.str;
                      description = "Class that users must have.";
                      default = "inetOrgPerson";
                    };
                    userEmailAttribute = mkOption {
                      type = types.str;
                      description = "Attribute for a users email.";
                      default = "mail";
                    };
                    userFilter = mkOption {
                      type = types.str;
                      description = "LDAP or [Entra ID](https://bitwarden.com/help/microsoft-entra-id/#specify-sync-filters) filter for users.";
                      example = "(memberOf=cn=sales,ou=groups,dc=example,dc=com)";
                      default = "";
                    };

                    groups = mkOption {
                      type = types.bool;
                      default = false;
                      description = "Whether to sync LDAP groups into Bitwarden.";
                    };
                    groupPath = mkOption {
                      type = types.str;
                      description = "Group directory, relative to root.";
                      default = "ou=groups";
                    };
                    groupObjectClass = mkOption {
                      type = types.str;
                      description = "A class that groups will have.";
                      default = "groupOfNames";
                    };
                    groupNameAttribute = mkOption {
                      type = types.str;
                      description = "Attribute for a name of group.";
                      default = "cn";
                    };
                    groupFilter = mkOption {
                      type = types.str;
                      description = "LDAP or [Entra ID](https://bitwarden.com/help/microsoft-entra-id/#specify-sync-filters) filter for groups.";
                      example = "(cn=sales)";
                      default = "";
                    };
                  };
                }
              );
            };

            secrets = {
              client_path_id = mkOption {
                type = types.str;
                description = "Path to file that contains Client ID.";
              };
              client_path_secret = mkOption {
                type = types.str;
                description = "Path to file that contains Client Secret.";
              };
            };
          };
        }
      );
    };

    secrets = {
      ldap = mkOption {
        type = types.str;
        description = "Path to file that contains LDAP password for user in {option}`ldap.username`";
      };

      entra = mkOption {
        type = types.str;
        description = "Path to file that contains the client secret of the Entra ID app registration.";
      };
    };
  };

  config = mkIf cfg.enable {
    assertions = [
      {
        assertion = cfg.organizations != { };
        message = "services.bitwarden-directory-connector-cli.organizations needs at least one organization.";
      }
    ]
    ++ mapAttrsToList (name: organization: {
      assertion = !(organization.sync.overwriteExisting && organization.sync.largeImport);
      message = "services.bitwarden-directory-connector-cli.organizations.${name}.sync can't use overwriteExisting and largeImport together.";
    }) cfg.organizations;

    users.groups."${cfg.user}" = { };
    users.users."${cfg.user}" = {
      isSystemUser = true;
      group = cfg.user;
    };

    systemd = {
      timers = mapAttrs' (
        name: _:
        nameValuePair "bitwarden-directory-connector-cli-${name}" {
          description = "Sync timer for Bitwarden Directory Connector (${name})";
          wantedBy = [ "timers.target" ];
          after = [ "network-online.target" ];
          wants = [ "network-online.target" ];
          timerConfig = {
            OnCalendar = cfg.interval;
            RandomizedDelaySec = cfg.randomizedDelaySec;
            FixedRandomDelay = true;
            Unit = "bitwarden-directory-connector-cli-${name}.service";
            Persistent = true;
          };
        }
      ) cfg.organizations;

      services = mapAttrs' (
        name: organization:
        nameValuePair "bitwarden-directory-connector-cli-${name}" {
          description = "Main process for Bitwarden Directory Connector (${name})";
          path = [ pkgs.jq ];

          environment = {
            BITWARDENCLI_CONNECTOR_APPDATA_DIR = "%S/bitwarden-directory-connector-cli-${name}";
            BITWARDENCLI_CONNECTOR_PLAINTEXT_SECRETS = "true";
          };

          preStart = ''
            set -eo pipefail

            ${lib.getExe cfg.package} config server ${cfg.domain}

            jq -s "add
              | del(.accessToken)  # the API key may have changed, get a new token
              | del(.lastUserSync) # re-fetch unchanged AD users, they may now match the filter
            " data.json ${settings organization} > data.json.tmp
            mv -f data.json.tmp data.json

            # now login to set credentials
            export BW_CLIENTID="$(< ${escapeShellArg organization.secrets.client_path_id})"
            export BW_CLIENTSECRET="$(< ${escapeShellArg organization.secrets.client_path_secret})"
            ${lib.getExe cfg.package} login

            # final config
            ${lib.getExe cfg.package} config directory ${toString directory.type}
            ${lib.getExe cfg.package} config ${directory.secret} --secretfile ${cfg.secrets.${cfg.directory}}
          '';

          serviceConfig = {
            Type = "oneshot";
            User = "${cfg.user}";
            PrivateTmp = true;
            StateDirectory = "bitwarden-directory-connector-cli-${name}";
            StateDirectoryMode = "0700";
            UMask = "0077";
            WorkingDirectory = "%S/bitwarden-directory-connector-cli-${name}";
            ExecStart = "${lib.getExe cfg.package} sync";
          };
        }
      ) cfg.organizations;
    };
  };

  meta = { inherit (pkgs.bitwarden-directory-connector-cli.meta) maintainers; };
}
