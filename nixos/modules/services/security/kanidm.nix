{
  config,
  lib,
  options,
  pkgs,
  ...
}:
let
  inherit (lib)
    any
    attrNames
    attrValues
    concatLines
    concatLists
    converge
    filter
    filterAttrs
    filterAttrsRecursive
    flip
    foldl'
    getExe
    hasInfix
    hasPrefix
    isStorePath
    last
    mapAttrsToList
    mkEnableOption
    mkForce
    mkIf
    mkMerge
    mkOption
    mkOrder
    mkPackageOption
    mkRenamedOptionModule
    optional
    optionals
    optionalString
    recursiveUpdate
    splitString
    types
    unique
    versionAtLeast
    ;

  cfg = config.services.kanidm;
  settingsFormat = pkgs.formats.toml { };
  jsonFormat = pkgs.formats.json { };

  # Remove null values, so we can document optional values that don't end up in the generated TOML file.
  filterConfig = converge (filterAttrsRecursive (_: v: v != null));
  serverConfigFile = settingsFormat.generate "server.toml" (filterConfig cfg.server.settings);
  clientConfigFile = settingsFormat.generate "kanidm-config.toml" (filterConfig cfg.client.settings);
  unixConfigFile = settingsFormat.generate "kanidm-unixd.toml" (filterConfig cfg.unix.settings);
  mailConfigFile = settingsFormat.generate "kanidm-mail-sender.toml" (
    recursiveUpdate (filterConfig cfg.mail-sender.settings) {
      token = "\${TOKEN}";
      mail_password = "\${MAIL_PASSWORD}";
    }
  );

  entryManagementDir = pkgs.linkFarm "kanidm-entry-management" (
    mapAttrsToList (name: value: {
      name = "${name}.json";
      path = jsonFormat.generate "${name}.json" value;
    }) cfg.server.entryManagement.migrations
  );

  provisionSecretFiles = filter (x: x != null) (
    [
      cfg.provision.idmAdminPasswordFile
      cfg.provision.adminPasswordFile
    ]
    ++ optional (cfg.provision.extraJsonFile != null) cfg.provision.extraJsonFile
    ++ mapAttrsToList (_: x: x.basicSecretFile) cfg.provision.systems.oauth2
  );
  mailSenderSecretFiles = [
    cfg.mail-sender.tokenFile
    cfg.mail-sender.mailPasswordFile
  ];
  secretPaths = [
    cfg.server.settings.tls_chain
    cfg.server.settings.tls_key
  ]
  ++ (optionals cfg.provision.enable provisionSecretFiles)
  ++ (optionals cfg.mail-sender.enable mailSenderSecretFiles);
  enableServerBackup = cfg.server.enable && (cfg.server.settings.online_backup.versions != 0);

  # Merge bind mount paths and remove paths where a prefix is already mounted.
  # This makes sure that if e.g. the tls_chain is in the nix store and /nix/store is already in the mount
  # paths, no new bind mount is added. Adding subpaths caused problems on ofborg.
  hasDirPrefix =
    prefix: path:
    let
      normalizedDir = builtins.match "(.*[^/])/*" (toString prefix);
      normalizedPrefix =
        (if normalizedDir != null then builtins.head normalizedDir else toString prefix) + "/";
    in
    hasPrefix normalizedPrefix (toString path);
  hasPrefixInList = list: newPath: any (path: hasDirPrefix path newPath) list;
  mergePaths = foldl' (
    merged: newPath:
    let
      # If the new path is a prefix to some existing path, we need to filter it out. We make sure the prefix is a directory.
      filteredPaths = filter (p: !hasDirPrefix newPath p) merged;
      # If a prefix of the new path is already in the list, do not add it
      filteredNew = optional (!hasPrefixInList filteredPaths newPath) newPath;
    in
    filteredPaths ++ filteredNew
  ) [ ];

  defaultServiceConfig = {
    # Setting the type to notify enables additional healthchecks, ensuring units
    # after and requiring kanidm-* wait for it to complete startup
    Type = "notify";
    BindReadOnlyPaths = [
      "/nix/store"
      # For healthcheck notifications
      "/run/systemd/notify"
      "-/etc/resolv.conf"
      "-/etc/nsswitch.conf"
      "-/etc/hosts"
      "-/etc/localtime"
    ];
    CapabilityBoundingSet = [ ];
    # ProtectClock= adds DeviceAllow=char-rtc r
    DeviceAllow = "";
    # Implies ProtectSystem=strict, which re-mounts all paths
    # DynamicUser = true;
    LockPersonality = true;
    MemoryDenyWriteExecute = true;
    NoNewPrivileges = true;
    PrivateDevices = true;
    PrivateMounts = true;
    PrivateNetwork = true;
    PrivateTmp = true;
    PrivateUsers = true;
    ProcSubset = "pid";
    ProtectClock = true;
    ProtectHome = true;
    ProtectHostname = true;
    # Would re-mount paths ignored by temporary root
    #ProtectSystem = "strict";
    ProtectControlGroups = true;
    ProtectKernelLogs = true;
    ProtectKernelModules = true;
    ProtectKernelTunables = true;
    ProtectProc = "invisible";
    RestrictAddressFamilies = [ ];
    RestrictNamespaces = true;
    RestrictRealtime = true;
    RestrictSUIDSGID = true;
    SystemCallArchitectures = "native";
    SystemCallFilter = [
      "@system-service"
      "~@privileged @resources @setuid @keyring"
    ];
    # Does not work well with the temporary root
    #UMask = "0066";
  };

  mkPresentOption =
    what:
    mkOption {
      description = "Whether to ensure that this ${what} is present or absent.";
      type = types.bool;
      default = true;
    };

  filterPresent = filterAttrs (_: v: v.present);

  provisionStateJson = pkgs.writeText "provision-state.json" (
    builtins.toJSON { inherit (cfg.provision) groups persons systems; }
  );

  scriptingArg = optionalString (versionAtLeast cfg.package.version "1.9") "scripting";

  # Only recover the admin account if a password should explicitly be provisioned
  # for the account. Otherwise it is not needed for provisioning.
  maybeRecoverAdmin = optionalString (cfg.provision.adminPasswordFile != null) ''
    KANIDM_ADMIN_PASSWORD=$(< ${cfg.provision.adminPasswordFile})
    # We always reset the admin account password if a desired password was specified.
    if ! KANIDM_RECOVER_ACCOUNT_PASSWORD=$KANIDM_ADMIN_PASSWORD ${cfg.package}/bin/kanidmd ${scriptingArg} recover-account -c ${serverConfigFile} admin --from-environment >/dev/null; then
      echo "Failed to recover admin account" >&2
      exit 1
    fi
  '';

  # Recover the idm_admin account. If a password should explicitly be provisioned
  # for the account we set it, otherwise we generate a new one because it is required
  # for provisioning.
  recoverIdmAdmin =
    if cfg.provision.idmAdminPasswordFile != null then
      ''
        KANIDM_IDM_ADMIN_PASSWORD=$(< ${cfg.provision.idmAdminPasswordFile})
        # We always reset the idm_admin account password if a desired password was specified.
        if ! KANIDM_RECOVER_ACCOUNT_PASSWORD=$KANIDM_IDM_ADMIN_PASSWORD ${cfg.package}/bin/kanidmd ${scriptingArg} recover-account -c ${serverConfigFile} idm_admin --from-environment >/dev/null; then
          echo "Failed to recover idm_admin account" >&2
          exit 1
        fi
      ''
    else if versionAtLeast cfg.package.version "1.9" then
      ''
        # Recover idm_admin account
        if ! recover_out=$(${cfg.package}/bin/kanidmd scripting recover-account -c ${serverConfigFile} idm_admin); then
          echo "$recover_out" >&2
          echo "kanidm provision: Failed to recover idm_admin account" >&2
          exit 1
        fi

        if ! KANIDM_IDM_ADMIN_PASSWORD=$(${getExe pkgs.jq} -r .output <<< "$recover_out"); then
          echo "$recover_out" >&2
          echo "kanidm provision: Failed to parse password for idm_admin account" >&2
          exit 1
        fi
      ''
    else
      ''
        # Recover idm_admin account
        if ! recover_out=$(${cfg.package}/bin/kanidmd recover-account -c ${serverConfigFile} idm_admin -o json); then
          echo "$recover_out" >&2
          echo "kanidm provision: Failed to recover idm_admin account" >&2
          exit 1
        fi

        if ! KANIDM_IDM_ADMIN_PASSWORD=$(grep '{"password' <<< "$recover_out" | ${getExe pkgs.jq} -r .password); then
          echo "$recover_out" >&2
          echo "kanidm provision: Failed to parse password for idm_admin account" >&2
          exit 1
        fi
      '';

  finalJson =
    if cfg.provision.extraJsonFile != null then
      ''
        <(${lib.getExe pkgs.yq-go} '. *+ load("${cfg.provision.extraJsonFile}") | (.. | select(type == "!!seq")) |= unique' ${provisionStateJson})
      ''
    else
      provisionStateJson;

  postStartScript = pkgs.writeShellScript "post-start" ''
    set -euo pipefail

    # Wait for the kanidm server to come online
    count=0
    while ! ${getExe pkgs.curl} -L --silent --max-time 1 --connect-timeout 1 --fail \
       ${optionalString cfg.provision.acceptInvalidCerts "--insecure"} \
       ${cfg.provision.instanceUrl} >/dev/null
    do
      sleep 1
      if [[ "$count" -eq 30 ]]; then
        echo "Tried for at least 30 seconds, giving up..."
        exit 1
      fi
      count=$((++count))
    done

    ${recoverIdmAdmin}
    ${maybeRecoverAdmin}

    KANIDM_PROVISION_IDM_ADMIN_TOKEN=$KANIDM_IDM_ADMIN_PASSWORD \
      ${getExe pkgs.kanidm-provision} \
        ${optionalString (!cfg.provision.autoRemove) "--no-auto-remove"} \
        ${optionalString cfg.provision.acceptInvalidCerts "--accept-invalid-certs"} \
        --url "${cfg.provision.instanceUrl}" \
        --state ${finalJson}
  '';

  serverPort =
    let
      address = cfg.server.settings.bindaddress;
    in
    # ipv6:
    if hasInfix "]:" address then
      last (splitString "]:" address)
    else
    # ipv4:
    if hasInfix "." address then
      last (splitString ":" address)
    # default is 8443
    else
      throw "Address not parseable as IPv4 nor IPv6.";

  addKaniSshKeys = cfg.unix.enable && cfg.unix.sshIntegration;
in
{
  imports = [
    (mkRenamedOptionModule
      [ "services" "kanidm" "enableServer" ]
      [ "services" "kanidm" "server" "enable" ]
    )
    (mkRenamedOptionModule
      [ "services" "kanidm" "serverSettings" ]
      [ "services" "kanidm" "server" "settings" ]
    )
    (mkRenamedOptionModule
      [ "services" "kanidm" "enableClient" ]
      [ "services" "kanidm" "client" "enable" ]
    )
    (mkRenamedOptionModule
      [ "services" "kanidm" "clientSettings" ]
      [ "services" "kanidm" "client" "settings" ]
    )
    (mkRenamedOptionModule [ "services" "kanidm" "enablePam" ] [ "services" "kanidm" "unix" "enable" ])
    (mkRenamedOptionModule
      [ "services" "kanidm" "unixSettings" ]
      [ "services" "kanidm" "unix" "settings" ]
    )
  ];

  options.services.kanidm = {
    package = mkPackageOption pkgs "kanidm" {
      example = "kanidm_1_8";
      extraDescription = "Must be set to an explicit version.";
    };

    server.enable = mkEnableOption "the Kanidm server";

    server.entryManagement.migrations = mkOption {
      description = ''
        Entry management (migrations) to apply to the Kanidm database.
        These are JSON formatted person and group records that are imported to the server on startup.
        Keys of this attribute set should follow the pattern `xx-name` (e.g. `00-base`, `99-accounts`),
        and values are the JSON representation of the migration.
        See [the documentation](https://kanidm.github.io/kanidm/stable/entry_management.html)
        for details on the record syntax.
      '';
      default = { };
      type = types.attrsOf jsonFormat.type;
      example = {
        "00-base" = {
          id = "a2b58e97-0aaf-4b04-a4e4-7984616fe1df";
          assertions = [
            {
              state = "present";
              id = "0ee875bd-408d-4ff9-85ca-c162f262493d";
              class = [
                "person"
                "account"
              ];
              name = "tobias";
              displayname = "Tobias";
            }
          ];
        };
      };
    };

    server.settings = mkOption {
      type = types.submodule {
        freeformType = settingsFormat.type;

        options = {
          bindaddress = mkOption {
            description = "Address/port combination the webserver binds to.";
            example = "[::1]:8443";
            default = "127.0.0.1:8443";
            type = types.str;
          };
          # Should be optional but toml does not accept null
          ldapbindaddress = mkOption {
            description = ''
              Address and port the LDAP server is bound to. Setting this to `null` disables the LDAP interface.
            '';
            example = "[::1]:636";
            default = null;
            type = types.nullOr types.str;
          };
          origin = mkOption {
            description = "The origin of your Kanidm instance. Must have https as protocol.";
            example = "https://idm.example.org";
            type = types.strMatching "^https://.*";
          };
          domain = mkOption {
            description = ''
              The `domain` that Kanidm manages. Must be below or equal to the domain
              specified in `server.settings.origin`.
              This can be left at `null`, only if your instance has the role `ReadOnlyReplica`.
              While it is possible to change the domain later on, it requires extra steps!
              Please consider the warnings and execute the steps described
              [in the documentation](https://kanidm.github.io/kanidm/stable/domain_rename.html).
            '';
            example = "example.org";
            default = null;
            type = types.nullOr types.str;
          };
          db_path = mkOption {
            description = "Path to Kanidm database.";
            default = "/var/lib/kanidm/kanidm.db";
            readOnly = true;
            type = types.path;
          };
          tls_chain = mkOption {
            description = "TLS chain in pem format.";
            type = types.path;
          };
          tls_key = mkOption {
            description = "TLS key in pem format.";
            type = types.path;
          };
          log_level = mkOption {
            description = "Log level of the server.";
            default = "info";
            type = types.enum [
              "info"
              "debug"
              "trace"
            ];
          };
          role = mkOption {
            description = "The role of this server. This affects the replication relationship and thereby available features.";
            default = "WriteReplica";
            type = types.enum [
              "WriteReplica"
              "WriteReplicaNoUI"
              "ReadOnlyReplica"
            ];
          };
          online_backup = {
            path = mkOption {
              description = "Path to the output directory for backups.";
              type = types.path;
              default = "/var/lib/kanidm/backups";
            };
            schedule = mkOption {
              description = "The schedule for backups in cron format.";
              type = types.str;
              default = "00 22 * * *";
            };
            versions = mkOption {
              description = ''
                Number of backups to keep.

                The default is set to `0`, in order to disable backups by default.
              '';
              type = types.ints.unsigned;
              default = 0;
              example = 7;
            };
          };
        };
      };
      default = { };
      description = ''
        Settings for Kanidm, see
        [the documentation](https://kanidm.github.io/kanidm/stable/server_configuration.html)
        and [example configuration](https://github.com/kanidm/kanidm/blob/master/examples/server.toml)
        for possible values.
      '';
    };

    client.enable = mkEnableOption "the Kanidm client";
    client.settings = mkOption {
      type = types.submodule {
        freeformType = settingsFormat.type;

        options.uri = mkOption {
          description = "Address of the Kanidm server.";
          example = "http://127.0.0.1:8080";
          type = types.str;
        };
      };
      description = ''
        Configure Kanidm clients, needed for the PAM daemon. See
        [the documentation](https://kanidm.github.io/kanidm/stable/client_tools.html#kanidm-configuration)
        and [example configuration](https://github.com/kanidm/kanidm/blob/master/examples/config)
        for possible values.
      '';
    };

    unix = {
      enable = mkEnableOption "the Kanidm PAM and NSS integration";
      sshIntegration = mkEnableOption "Kanidm SSH keys login";
    };
    unix.settings = mkOption {
      type = types.submodule {
        freeformType = settingsFormat.type;

        options = {
          kanidm.pam_allowed_login_groups = mkOption {
            description = "Kanidm groups that are allowed to login using PAM.";
            example = "my_pam_group";
            type = types.listOf types.str;
          };
          hsm_pin_path = mkOption {
            description = "Path to a HSM pin.";
            default = "/var/cache/kanidm-unixd/hsm-pin";
            type = types.path;
          };
        };
      };
      description = ''
        Configure Kanidm unix daemon.
        See [the documentation](https://kanidm.github.io/kanidm/stable/integrations/pam_and_nsswitch.html#the-unix-daemon)
        and [example configuration](https://github.com/kanidm/kanidm/blob/master/examples/unixd)
        for possible values.
      '';
    };

    mail-sender = {
      enable = mkEnableOption "the Kanidm Mail Sender service";
      tokenFile = mkOption {
        description = "Path to a file containing the API token for the Kanidm Mail Sender. Do NOT use a file from the nix store here!";
        example = "/run/secrets/kanidm-mail-sender-token";
        type = types.path;
      };
      mailPasswordFile = mkOption {
        description = "Path to a file containing the mail_password for the Kanidm Mail Sender. Do NOT use a file from the nix store here!";
        example = "/run/secrets/kanidm-mail-sender-password";
        type = types.path;
      };
    };
    mail-sender.settings = mkOption {
      type = types.submodule {
        freeformType = settingsFormat.type;
        options = {
          schedule = mkOption {
            description = "A cron expression for how frequently the mail sender should check the mail queue for new messages. Defaults to every 5 seconds if not specified.";
            default = null;
            example = "*/5 * * * * * *";
            type = with types; nullOr str;
          };
          instance_display_name = mkOption {
            description = "The display name of your Kanidm instance. This is used in subject lines of messages to help identify the content to your users.";
            example = "Kanidm Localhost";
            type = types.str;
          };
          instance_url = mkOption {
            description = ''
              The url of your Kanidm instance. This is distinct to the client uri
              that the mail sender uses to connect to Kanidm. This is so that you
              can configure your mail sender to connect to a *specific* Kanidm
              instance, while still presenting a generic uri to users.
            '';
            example = "https://localhost:8443";
            type = types.str;
          };
          mail_from_address = mkOption {
            description = "The address that messages should be sent from.";
            example = "kanidm@example.com";
            type = types.str;
          };
          mail_reply_to_address = mkOption {
            description = "The reply-to address that will be set in messages.";
            example = "tobias@example.com";
            type = types.str;
          };
          mail_relay = mkOption {
            description = "The hostname/address of the outgoing SMTP relay. This must support TLS. You can specify the port as well if it is not the default (465).";
            example = "smtps://smtp.example.com:12345";
            type = types.str;
          };
          mail_username = mkOption {
            description = "The username to authenticate to the SMTP relay as.";
            example = "kanidm@example.com";
            type = types.str;
          };
          mail_connect_timeout_seconds = mkOption {
            description = "The timeout in seconds for connecting to the SMTP relay. Defaults to 15 seconds if not specified.";
            default = null;
            example = 15;
            type = with types; nullOr int;
          };
        };
      };
      description = ''
        Configure Kanidm Mail Sender.
        See [the documentation](https://kanidm.github.io/kanidm/stable/email_setup.html)
        and [example configuration](https://github.com/kanidm/kanidm/blob/master/examples/mail_sender.toml)
        for possible values.
      '';
    };

    provision = {
      enable = mkEnableOption "provisioning of groups, users and oauth2 resource servers";

      instanceUrl = mkOption {
        description = "The instance url to which the provisioning tool should connect.";
        default = "https://localhost:${serverPort}";
        defaultText = "https://localhost:<port from server.settings.bindaddress>";
        type = types.str;
      };

      acceptInvalidCerts = mkOption {
        description = ''
          Whether to allow invalid certificates when provisioning the target instance.
          By default this is only allowed when the instanceUrl is localhost. This is
          dangerous when used with an external URL.
        '';
        type = types.bool;
        default = hasPrefix "https://localhost:" cfg.provision.instanceUrl;
        defaultText = ''hasPrefix "https://localhost:" cfg.provision.instanceUrl'';
      };

      adminPasswordFile = mkOption {
        description = "Path to a file containing the admin password for kanidm. Do NOT use a file from the nix store here!";
        example = "/run/secrets/kanidm-admin-password";
        default = null;
        type = types.nullOr types.path;
      };

      idmAdminPasswordFile = mkOption {
        description = ''
          Path to a file containing the idm admin password for kanidm. Do NOT use a file from the nix store here!
          If this is not given but provisioning is enabled, the idm_admin password will be reset on each restart.
        '';
        example = "/run/secrets/kanidm-idm-admin-password";
        default = null;
        type = types.nullOr types.path;
      };

      autoRemove = mkOption {
        description = ''
          Determines whether deleting an entity in this provisioning config should automatically
          cause them to be removed from kanidm, too. This works because the provisioning tool tracks
          all entities it has ever created. If this is set to false, you need to explicitly specify
          `present = false` to delete an entity.
        '';
        type = types.bool;
        default = true;
      };

      extraJsonFile = mkOption {
        description = ''
          A JSON file for provisioning persons, groups & systems.
          Options set in this file take precedence over values set using the other options.
          The files get deeply merged, and deduplicated.
          The accepted JSON schema can be found at <https://github.com/oddlama/kanidm-provision#json-schema>.
        '';
        type = types.nullOr types.path;
        default = null;
      };

      groups = mkOption {
        description = "Provisioning of kanidm groups";
        default = { };
        type = types.attrsOf (
          types.submodule (groupSubmod: {
            freeformType = jsonFormat.type;
            options = {
              present = mkPresentOption "group";

              members = mkOption {
                description = "List of kanidm entities (persons, groups, ...) which are part of this group.";
                type = types.listOf types.str;
                apply = unique;
                default = [ ];
              };

              overwriteMembers = mkOption {
                description = ''
                  Whether the member list should be overwritten each time (true) or appended
                  (false). Append mode allows interactive group management in addition to the
                  declared members. Also, future member removals cannot be reflected
                  automatically in append mode.
                '';
                type = types.bool;
                default = true;
              };
            };
            config.members = concatLists (
              flip mapAttrsToList cfg.provision.persons (
                person: personCfg:
                optional (
                  personCfg.present && builtins.elem groupSubmod.config._module.args.name personCfg.groups
                ) person
              )
            );
          })
        );
      };

      persons = mkOption {
        description = "Provisioning of kanidm persons";
        default = { };
        type = types.attrsOf (
          types.submodule {
            freeformType = jsonFormat.type;
            options = {
              present = mkPresentOption "person";

              displayName = mkOption {
                description = "Display name";
                type = types.str;
                example = "My User";
              };

              legalName = mkOption {
                description = "Full legal name";
                type = types.nullOr types.str;
                example = "Jane Doe";
                default = null;
              };

              mailAddresses = mkOption {
                description = "Mail addresses. First given address is considered the primary address.";
                type = types.listOf types.str;
                example = [ "jane.doe@example.com" ];
                default = [ ];
              };

              groups = mkOption {
                description = "List of groups this person should belong to.";
                type = types.listOf types.str;
                apply = unique;
                default = [ ];
              };
            };
          }
        );
      };

      systems.oauth2 = mkOption {
        description = "Provisioning of oauth2 resource servers";
        default = { };
        type = types.attrsOf (
          types.submodule {
            freeformType = jsonFormat.type;
            options = {
              present = mkPresentOption "oauth2 resource server";

              public = mkOption {
                description = "Whether this is a public client (enforces PKCE, doesn't use a basic secret)";
                type = types.bool;
                default = false;
              };

              displayName = mkOption {
                description = "Display name";
                type = types.str;
                example = "Some Service";
              };

              originUrl = mkOption {
                description = "The redirect URL of the service. These need to exactly match the OAuth2 redirect target";
                type =
                  let
                    originStrType = types.strMatching ".*://?.*$";
                  in
                  types.either originStrType (types.nonEmptyListOf originStrType);
                example = "https://someservice.example.com/auth/login";
              };

              originLanding = mkOption {
                description = "When redirecting from the Kanidm Apps Listing page, some linked applications may need to land on a specific page to trigger oauth2/oidc interactions.";
                type = types.str;
                example = "https://someservice.example.com/home";
              };

              basicSecretFile = mkOption {
                description = ''
                  The basic secret to use for this service. If null, the random secret generated
                  by kanidm will not be touched. Do NOT use a path from the nix store here!
                '';
                type = types.nullOr types.path;
                example = "/run/secrets/some-oauth2-basic-secret";
                default = null;
              };

              imageFile = mkOption {
                description = ''
                  Application image to display in the WebUI.
                  Kanidm supports "image/jpeg", "image/png", "image/gif", "image/svg+xml", and "image/webp".
                  The image will be uploaded each time kanidm-provision is run.
                '';
                type = types.nullOr types.path;
                default = null;
              };

              enableLocalhostRedirects = mkOption {
                description = "Allow localhost redirects. Only for public clients.";
                type = types.bool;
                default = false;
              };

              enableLegacyCrypto = mkOption {
                description = "Enable legacy crypto on this client. Allows JWT signing algorthms like RS256.";
                type = types.bool;
                default = false;
              };

              allowInsecureClientDisablePkce = mkOption {
                description = ''
                  Disable PKCE on this oauth2 resource server to work around insecure clients
                  that may not support it. You should request the client to enable PKCE!
                  Only for non-public clients.
                '';
                type = types.bool;
                default = false;
              };

              preferShortUsername = mkOption {
                description = "Use 'name' instead of 'spn' in the preferred_username claim";
                type = types.bool;
                default = false;
              };

              scopeMaps = mkOption {
                description = ''
                  Maps kanidm groups to returned oauth scopes.
                  See [Scope Relations](https://kanidm.github.io/kanidm/stable/integrations/oauth2.html#scope-relationships) for more information.
                '';
                type = types.attrsOf (types.listOf types.str);
                default = { };
              };

              supplementaryScopeMaps = mkOption {
                description = ''
                  Maps kanidm groups to additionally returned oauth scopes.
                  See [Scope Relations](https://kanidm.github.io/kanidm/stable/integrations/oauth2.html#scope-relationships) for more information.
                '';
                type = types.attrsOf (types.listOf types.str);
                default = { };
              };

              removeOrphanedClaimMaps = mkOption {
                description = "Whether claim maps not specified here but present in kanidm should be removed from kanidm.";
                type = types.bool;
                default = true;
              };

              claimMaps = mkOption {
                description = ''
                  Adds additional claims (and values) based on which kanidm groups an authenticating party belongs to.
                  See [Claim Maps](https://kanidm.github.io/kanidm/master/integrations/oauth2.html#custom-claim-maps) for more information.
                '';
                default = { };
                type = types.attrsOf (
                  types.submodule {
                    options = {
                      joinType = mkOption {
                        description = ''
                          Determines how multiple values are joined to create the claim value.
                          See [Claim Maps](https://kanidm.github.io/kanidm/master/integrations/oauth2.html#custom-claim-maps) for more information.
                        '';
                        type = types.enum [
                          "array"
                          "csv"
                          "ssv"
                        ];
                        default = "array";
                      };

                      valuesByGroup = mkOption {
                        description = "Maps kanidm groups to values for the claim.";
                        default = { };
                        type = types.attrsOf (types.listOf types.str);
                      };
                    };
                  }
                );
              };
            };
          }
        );
      };
    };
  };

  config =
    mkIf (cfg.client.enable || cfg.server.enable || cfg.unix.enable || cfg.mail-sender.enable)
      {
        warnings = lib.optionals (cfg.package.eolMessage != "") [ cfg.package.eolMessage ];
        services.kanidm = {
          unix.settings.version = "2";
          server.settings.version = "2";
          server.settings.migration_path = "${entryManagementDir}";
        };

        assertions =
          let
            entityList =
              type: attrs: flip mapAttrsToList (filterPresent attrs) (name: _: { inherit type name; });
            entities =
              entityList "group" cfg.provision.groups
              ++ entityList "person" cfg.provision.persons
              ++ entityList "oauth2" cfg.provision.systems.oauth2;

            # Accumulate entities by name. Track corresponding entity types for later duplicate check.
            entitiesByName = foldl' (
              acc: { type, name }: acc // { ${name} = (acc.${name} or [ ]) ++ [ type ]; }
            ) { } entities;

            invalidEntryManagementNames = filter (name: builtins.match "[0-9]{2}-.+" name == null) (
              attrNames cfg.server.entryManagement.migrations
            );
          in
          [
            {
              assertion = cfg.unix.enable -> !(cfg.unix.settings ? pam_allowed_login_groups);
              message = ''
                <option>services.kanidm.unix.settings.pam_allowed_login_groups</option> has been renamed
                to <option>services.kanidm.unix.settings.kanidm.pam_allowed_login_groups</option>.
                Please change your usage.
              '';
            }
            {
              assertion =
                !cfg.server.enable
                || ((cfg.server.settings.tls_chain or null) == null)
                || (!isStorePath cfg.server.settings.tls_chain);
              message = ''
                <option>services.kanidm.server.settings.tls_chain</option> points to
                a file in the Nix store. You should use a quoted absolute path to
                prevent this.
              '';
            }
            {
              assertion =
                !cfg.server.enable
                || ((cfg.server.settings.tls_key or null) == null)
                || (!isStorePath cfg.server.settings.tls_key);
              message = ''
                <option>services.kanidm.server.settings.tls_key</option> points to
                a file in the Nix store. You should use a quoted absolute path to
                prevent this.
              '';
            }
            {
              assertion = !cfg.client.enable || options.services.kanidm.client.settings.isDefined;
              message = ''
                <option>services.kanidm.client.settings</option> needs to be configured
                if the client is enabled.
              '';
            }
            {
              assertion = !cfg.unix.enable || options.services.kanidm.client.settings.isDefined;
              message = ''
                <option>services.kanidm.client.settings</option> needs to be configured
                for the PAM daemon to connect to the Kanidm server.
              '';
            }
            {
              assertion =
                !cfg.server.enable
                || (
                  cfg.server.settings.domain == null
                  -> cfg.server.settings.role == "WriteReplica" || cfg.server.settings.role == "WriteReplicaNoUI"
                );
              message = ''
                <option>services.kanidm.server.settings.domain</option> can only be set if this instance
                is not a ReadOnlyReplica. Otherwise the db would inherit it from
                the instance it follows.
              '';
            }
            {
              assertion = cfg.provision.enable -> cfg.server.enable;
              message = "<option>services.kanidm.provision</option> requires <option>services.kanidm.server.enable</option> to be true";
            }
            # If any secret is provisioned, the kanidm package must have some required patches applied to it
            {
              assertion =
                (
                  cfg.provision.enable
                  && (
                    cfg.provision.adminPasswordFile != null
                    || cfg.provision.idmAdminPasswordFile != null
                    || any (x: x.basicSecretFile != null) (attrValues (filterPresent cfg.provision.systems.oauth2))
                  )
                )
                -> cfg.package.enableSecretProvisioning;
              message = ''
                Specifying an admin account password or oauth2 basicSecretFile requires kanidm to be built with the secret provisioning patches.
                You may want to set `services.kanidm.package = pkgs.kanidm.withSecretProvisioning;`.
              '';
            }
            # Entry Management file name validation
            {
              assertion = invalidEntryManagementNames == [ ];
              message = ''
                The keys in <option>services.kanidm.server.entryManagement.migrations</option> must follow the pattern `XX-<name>` where `XX` is a two-digit number (e.g., "00-base", "99-accounts").
                Invalid keys found: ${toString invalidEntryManagementNames}
              '';
            }
            # Entity names must be globally unique:
            (
              let
                # Filter all names that occurred in more than one entity type.
                duplicateNames = filterAttrs (_: v: builtins.length v > 1) entitiesByName;
              in
              {
                assertion = cfg.provision.enable -> duplicateNames == { };
                message = ''
                  services.kanidm.provision requires all entity names (group, person, oauth2, ...) to be unique!
                  ${concatLines (mapAttrsToList (name: xs: "  - '${name}' used as:${toString xs}") duplicateNames)}'';
              }
            )
          ]
          ++ concatLists (
            flip mapAttrsToList (filterPresent cfg.provision.systems.oauth2) (
              oauth2: oauth2Cfg:
              concatLists (
                flip mapAttrsToList oauth2Cfg.claimMaps (
                  claim: claimCfg: [
                    # At least one group must map to a value in each claim map
                    (mkIf (cfg.provision.extraJsonFile == null) {
                      assertion =
                        (cfg.provision.enable && cfg.server.enable)
                        -> any (xs: xs != [ ]) (attrValues claimCfg.valuesByGroup);
                      message = "services.kanidm.provision.systems.oauth2.${oauth2}.claimMaps.${claim} does not specify any values for any group";
                    })
                    # Public clients cannot define a basic secret
                    {
                      assertion =
                        (cfg.provision.enable && cfg.server.enable && oauth2Cfg.public)
                        -> oauth2Cfg.basicSecretFile == null;
                      message = "services.kanidm.provision.systems.oauth2.${oauth2} is a public client and thus cannot specify a basic secret";
                    }
                    # Public clients cannot disable PKCE
                    {
                      assertion =
                        (cfg.provision.enable && cfg.server.enable && oauth2Cfg.public)
                        -> !oauth2Cfg.allowInsecureClientDisablePkce;
                      message = "services.kanidm.provision.systems.oauth2.${oauth2} is a public client and thus cannot disable PKCE";
                    }
                    # Non-public clients cannot enable localhost redirects
                    {
                      assertion =
                        (cfg.provision.enable && cfg.server.enable && !oauth2Cfg.public)
                        -> !oauth2Cfg.enableLocalhostRedirects;
                      message = "services.kanidm.provision.systems.oauth2.${oauth2} is a non-public client and thus cannot enable localhost redirects";
                    }
                  ]
                )
              )
            )
          );

        environment.systemPackages = mkIf cfg.client.enable [ cfg.package ];

        systemd.tmpfiles.settings."10-kanidm" = mkIf enableServerBackup {
          ${cfg.server.settings.online_backup.path}.d = {
            mode = "0700";
            user = "kanidm";
            group = "kanidm";
          };
        };

        systemd.services.kanidm = mkIf cfg.server.enable {
          description = "kanidm identity management daemon";
          wantedBy = [ "multi-user.target" ];
          after = [ "network.target" ];
          serviceConfig = mkMerge [
            # Merge paths and ignore existing prefixes needs to sidestep mkMerge
            (
              defaultServiceConfig
              // {
                BindReadOnlyPaths = mergePaths (
                  defaultServiceConfig.BindReadOnlyPaths
                  ++ secretPaths
                  ++ (lib.optionals (cfg.provision.enable && !cfg.provision.acceptInvalidCerts) [
                    "-/etc/ssl"
                    "-/etc/static/ssl"
                  ])
                );
              }
            )
            {
              StateDirectory = "kanidm";
              StateDirectoryMode = "0700";
              RuntimeDirectory = "kanidmd";
              ExecStartPre = "${cfg.package}/bin/kanidmd domain rename -c ${serverConfigFile}";
              ExecStart = "${cfg.package}/bin/kanidmd server -c ${serverConfigFile}";
              ExecStartPost = mkIf cfg.provision.enable postStartScript;
              User = "kanidm";
              Group = "kanidm";

              BindPaths =
                [ ]
                # To store backups
                ++ optional enableServerBackup cfg.server.settings.online_backup.path
                ++ optional (
                  cfg.unix.enable && cfg.unix.settings ? home_mount_prefix
                ) cfg.unix.settings.home_mount_prefix;

              AmbientCapabilities = [ "CAP_NET_BIND_SERVICE" ];
              CapabilityBoundingSet = [ "CAP_NET_BIND_SERVICE" ];
              # This would otherwise override the CAP_NET_BIND_SERVICE capability.
              PrivateUsers = mkForce false;
              # Port needs to be exposed to the host network
              PrivateNetwork = mkForce false;
              RestrictAddressFamilies = [
                "AF_INET"
                "AF_INET6"
                "AF_UNIX"
              ];
            }
          ];
        };

        systemd.services.kanidm-unixd = mkIf cfg.unix.enable {
          description = "Kanidm PAM daemon";
          wantedBy = [ "multi-user.target" ];
          after = [ "network.target" ];
          restartTriggers = [
            unixConfigFile
            clientConfigFile
          ];
          serviceConfig = mkMerge [
            defaultServiceConfig
            {
              CacheDirectory = "kanidm-unixd";
              CacheDirectoryMode = "0700";
              RuntimeDirectory = "kanidm-unixd";
              ExecStart = "${cfg.package}/bin/kanidm_unixd";
              User = "kanidm-unixd";
              Group = "kanidm-unixd";

              BindReadOnlyPaths = [
                "-/etc/kanidm"
                "-/etc/static/kanidm"
                "-/etc/ssl"
                "-/etc/static/ssl"
                "-/etc/passwd"
                "-/etc/group"
              ];
              BindPaths = [
                # To create the socket
                "/run/kanidm-unixd:/var/run/kanidm-unixd"
              ];
              # Needs to connect to kanidmd
              PrivateNetwork = mkForce false;
              RestrictAddressFamilies = [
                "AF_INET"
                "AF_INET6"
                "AF_UNIX"
              ];
            }
          ];
          environment.RUST_LOG = "info";
        };

        systemd.services.kanidm-unixd-tasks = mkIf cfg.unix.enable {
          description = "Kanidm PAM home management daemon";
          wantedBy = [ "multi-user.target" ];
          after = [
            "network.target"
            "kanidm-unixd.service"
          ];
          partOf = [ "kanidm-unixd.service" ];
          restartTriggers = [
            unixConfigFile
            clientConfigFile
          ];
          serviceConfig = {
            ExecStart = "${cfg.package}/bin/kanidm_unixd_tasks";

            BindReadOnlyPaths = [
              "/nix/store"
              "-/etc/resolv.conf"
              "-/etc/nsswitch.conf"
              "-/etc/hosts"
              "-/etc/passwd"
              "-/etc/group"
              "-/etc/shadow"
              "-/etc/localtime"
              "-/etc/kanidm"
              "-/etc/static/kanidm"
            ];
            BindPaths = [
              # To manage home directories
              "/home"
              # To connect to kanidm-unixd
              "/run/kanidm-unixd:/var/run/kanidm-unixd"
            ];
            # CAP_DAC_OVERRIDE is needed to ignore ownership of unixd socket
            CapabilityBoundingSet = [
              "CAP_CHOWN"
              "CAP_FOWNER"
              "CAP_DAC_OVERRIDE"
              "CAP_DAC_READ_SEARCH"
            ];
            IPAddressDeny = "any";
            # Need access to users
            PrivateUsers = false;
            # Need access to home directories
            ProtectHome = false;
            RestrictAddressFamilies = [ "AF_UNIX" ];
            Restart = "on-failure";
          };
          environment.RUST_LOG = "info";
        };

        systemd.services.kanidm-mail-sender =
          let
            finalConfig = "\${RUNTIME_DIRECTORY}/mail-sender.toml";

            secretScript = pkgs.writeShellScriptBin "mail-sender-secrets-script" ''
              # Ensures created files are only readable by the user
              umask 0377

              export MAIL_PASSWORD="$(cat "''${CREDENTIALS_DIRECTORY}/mail-password-file")"
              export TOKEN="$(cat "''${CREDENTIALS_DIRECTORY}/token-file")"

              ${getExe pkgs.envsubst} -i "${mailConfigFile}" -o "${finalConfig}"
            '';
          in
          mkIf cfg.mail-sender.enable {
            description = "Kanidm Mail Sender daemon";
            wantedBy = [ "multi-user.target" ];
            after = [ "network.target" ];
            restartTriggers = [
              clientConfigFile
              mailConfigFile
            ];

            serviceConfig = lib.mkMerge [
              defaultServiceConfig
              {
                # kanidm-mail-sender doesn't seem to work with the notify service type
                Type = mkForce "simple";
                LoadCredential = [
                  "token-file:${cfg.mail-sender.tokenFile}"
                  "mail-password-file:${cfg.mail-sender.mailPasswordFile}"
                ];
                ExecStartPre = getExe secretScript;
                ExecStart = "${cfg.package}/bin/kanidm-mail-sender --client-config ${clientConfigFile} --mail-sender-config ${finalConfig}";
                DynamicUser = true;
                RuntimeDirectory = "kanidm-mail-sender";
                # Needs to connect to kanidmd
                PrivateNetwork = mkForce false;
                RestrictAddressFamilies = [
                  "AF_INET"
                  "AF_INET6"
                  "AF_UNIX"
                ];
                Restart = "on-failure";
              }
            ];
          };

        # These paths are hardcoded
        environment.etc = mkMerge [
          (mkIf cfg.server.enable { "kanidm/server.toml".source = serverConfigFile; })
          (mkIf options.services.kanidm.client.settings.isDefined {
            "kanidm/config".source = clientConfigFile;
          })
          (mkIf cfg.unix.enable { "kanidm/unixd".source = unixConfigFile; })
        ];

        system.nssModules = mkIf cfg.unix.enable [ cfg.package ];

        # Needs to be before "files" which is `mkBefore`
        system.nssDatabases.group = mkOrder 490 (optional cfg.unix.enable "kanidm");
        system.nssDatabases.passwd = mkOrder 490 (optional cfg.unix.enable "kanidm");

        users.groups = mkMerge [
          (mkIf cfg.server.enable { kanidm = { }; })
          (mkIf cfg.unix.enable { kanidm-unixd = { }; })
          (mkIf addKaniSshKeys { kanidm-authorized-keys = { }; })
        ];
        users.users = mkMerge [
          (mkIf cfg.server.enable {
            kanidm = {
              description = "Kanidm server";
              isSystemUser = true;
              group = "kanidm";
              packages = [ cfg.package ];
            };
          })
          (mkIf cfg.unix.enable {
            kanidm-unixd = {
              description = "Kanidm PAM daemon";
              isSystemUser = true;
              group = "kanidm-unixd";
            };
          })
          (mkIf addKaniSshKeys {
            kanidm-authorized-keys = {
              description = "Kanidm authorized keys delegate";
              isSystemUser = true;
              group = "kanidm-authorized-keys";
            };
          })
        ];

        # AuthorizedKeysCommand is displeased with `/nix/store` permissions
        services.openssh.settings = mkIf addKaniSshKeys {
          AuthorizedKeysCommand = "${config.security.wrapperDir}/kanidm_ssh_authorizedkeys %u";
          AuthorizedKeysCommandUser = "kanidm-authorized-keys";
        };

        security.wrappers.kanidm_ssh_authorizedkeys = mkIf addKaniSshKeys {
          owner = "root";
          group = "root";
          permissions = "a+rx";
          source = "${cfg.package}/bin/kanidm_ssh_authorizedkeys";
        };
      };

  meta.maintainers = with lib.maintainers; [
    adamcstephens
    Flakebi
    oddlama
    herbetom
  ];
  meta.buildDocsInSandbox = false;
}
