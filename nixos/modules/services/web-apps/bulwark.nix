{
  config,
  lib,
  pkgs,
  ...
}:
let
  inherit (lib)
    attrsToList
    concatMapAttrs
    concatStringsSep
    elem
    escapeShellArg
    filter
    filterAttrs
    filterAttrsRecursive
    hasSuffix
    isAttrs
    length
    literalExpression
    mapAttrs'
    mapAttrsRecursive
    mapAttrsToList
    mkEnableOption
    mkIf
    mkOption
    mkPackageOption
    nameValuePair
    naturalSort
    optional
    optionalAttrs
    pathIsRegularFile
    recursiveUpdate
    trivial
    ;

  inherit (lib.types)
    attrsOf
    bool
    coercedTo
    enum
    int
    listOf
    nullOr
    package
    path
    port
    str
    submodule
    ;

  cfg = config.services.bulwark;

  format = pkgs.formats.json { };

  # Remove null values
  filterConfig = lib.converge (filterAttrsRecursive (k: v: v != null));

  flattenAttrSet =
    key: keyName: value:
    nameValuePair key (map (it: { "${keyName}" = it.name; } // it.value) (attrsToList value));
  renameOptions =
    parent:
    mapAttrs' (
      name: value: nameValuePair (lib.strings.toCamelCase "${parent}_${name}") value
    ) cfg.settings."${parent}";

  loadCredentials = credentials: mapAttrsToList (n: path: "${n}:${path}") credentials;

  merge_level =
    parent_name: v:
    mapAttrs' (child_name: child_value: nameValuePair "${parent_name}_${child_name}" child_value) v;
  flatten =
    attrs: concatMapAttrs (n: v: if isAttrs v then flatten (merge_level n v) else { ${n} = v; }) attrs;

  filteredSettings = filterConfig (
    mapAttrs'
      (
        n: v:
        if n == "jmapServers" then
          flattenAttrSet n "id" v
        else if n == "domainBranding" then
          flattenAttrSet n "host" v
        else
          nameValuePair n v
      )
      (
        removeAttrs
          (
            cfg.settings
            // cfg.settings.branding
            // optionalAttrs cfg.settings.oauth.enabled (renameOptions "oauth")
          )
          [
            "branding"
            "oauth"
          ]
      )
  );

  credentials = filterAttrsRecursive (n: v: isAttrs v || hasSuffix "File" n) {
    settings = filteredSettings;
    admin = cfg.admin;
  };
  credentials_systemd = mapAttrsRecursive (
    path: _: "/run/credentials/bulwark.service/${concatStringsSep "_" path}"
  ) credentials;

  brandingModule = {
    appName = mkOption {
      type = str;
      default = "Webmail";
      description = "App name displayed in the UI, browser tab title, and PWA manifest.";
    };
  };
in
{
  options.services.bulwark = {
    enable = mkEnableOption "Bulwark, a modern, self-hosted webmail client for Stalwart Mail Server.";
    package = mkPackageOption pkgs "bulwark" { };

    hostname = mkOption {
      type = str;
      default = "::";
      description = "Hostname the server binds to.";
    };
    port = mkOption {
      type = port;
      default = 3000;
      description = "Port the server listens on.";
    };

    settings_data_dir = mkOption {
      type = str;
      default = "/var/lib/bulwark/settings";
      description = "Directory for storing encrypted settings files.";
    };
    plugin_secrets_dir = mkOption {
      type = str;
      default = "/var/lib/bulwark/plugin-secrets";
      description = "Directory for credentials users save for plugins, encrypted.";
    };
    admin_config_dir = mkOption {
      type = str;
      default = "/var/lib/bulwark/admin";
      description = ''
        Admin config dir. Everything inside is replaced when the service starts.
      '';
    };
    admin_state_dir = mkOption {
      type = str;
      default = "/var/lib/bulwark/admin-state";
      description = ''
        State dir - runtime mutations. Holds admin-state.json (login timestamps),
        audit.log, and the bootstrap setup token. Always read-write.
      '';
    };
    version_check_data_dir = mkOption {
      type = str;
      default = "/var/lib/bulwark/version-check";
      description = ''
        Version check dir - necessary to perform version checks.
      '';
    };

    updateCheck = mkOption {
      type = submodule {
        options = {
          enabled = mkOption {
            type = bool;
            default = true;
            description = "Whether to enable update checks";
          };
          url = mkOption {
            type = nullOr str;
            description = "Override the endpoint it checks. Takes priority over the on-disk state file.";
          };
        };
        config = mkIf config.enabled { };
      };
      default = { };
      description = "The app periodically checks for new releases and shows a notice";
    };

    telemetry = mkOption {
      type = submodule {
        options = {
          enabled = mkOption {
            type = bool;
            default = false;
            description = ''
              Anonymous instance telemetry is OPT-IN and disabled by default. Enabling it
              helps us understand how Bulwark is used so we can make the product better.
              Heartbeats contain no PII: version, platform, bucketed account counts, and
              feature toggles only - never email addresses, hostnames, or IPs. See
              https://bulwarkmail.org/docs/legal/privacy/telemetry for the full schema.
            '';
          };
          data_dir = mkOption {
            type = str;
            default = "/var/lib/bulwark/telemetry";
            description = "Directory for telemetry state: instance id, consent, login HMACs.";
          };
        };
        config = mkIf config.enabled { };
      };
      default = { };
      description = "Anonymous Telemetry";
    };

    settings = mkOption {
      type = submodule {
        freeformType = format.type;

        options = {
          jmapServerUrl = mkOption {
            type = nullOr str;
            description = "URL of your JMAP-compatible mail server (required unless `settings.allowCustomJmapEndpoint` is set).";
          };
          jmapServers = mkOption {
            type = attrsOf (submodule {
              freeformType = format.type;

              options = {
                label = mkOption {
                  type = str;
                  description = "Server label";
                };
                url = mkOption {
                  type = str;
                  description = "JMAP URL";
                };
                domains = mkOption {
                  type = listOf str;
                  description = "Email domains";
                };
              };
            });
            default = { };
            description = "Allow users to connect to multiple JMAP servers.";
          };
          jmapServerAutoPickByDomain = mkOption {
            type = bool;
            default = false;
            description = "When users type their email, automatically select the matching server from `settings.jmapServers`.";
          };
          allowCustomJmapEndpoint = mkOption {
            type = bool;
            default = false;
            description = ''
              Allow users to specify a custom JMAP server URL on the login form.
              When enabled, a "JMAP Server" field appears on the login page.
              Users can connect to any JMAP-compatible server.
            '';
          };

          stalwartFeaturesEnabled = mkOption {
            type = bool;
            default = true;
            description = ''
              Enable Stalwart-specific features (password change, sieve filters, etc.).
              Set to `false` to disable if using a non-Stalwart JMAP server.
            '';
          };

          oauth = mkOption {
            type = submodule {
              freeformType = format.type;

              options = {
                enabled = mkOption {
                  type = bool;
                  default = false;
                  description = "Set to `true` to use OAuth instead of basic JMAP authentication.";
                };
                only = mkOption {
                  type = bool;
                  default = false;
                  description = "Set to `true` to only allow OAuth login (hides username/password form).";
                };
                clientId = mkOption {
                  type = str;
                  description = "OAuth client ID registered with your identity provider.";
                };
                clientSecretFile = mkOption {
                  type = nullOr (coercedTo path toString str);
                  apply = v: if v != null then toString v else null;
                  description = "Path to a file containing the OAuth client secret (server-side only, never exposed to the browser).";
                };
                issuerUrl = mkOption {
                  type = str;
                  description = "OpenID Connect issuer URL for discovery.";
                };
                authorizeUrl = mkOption {
                  type = nullOr str;
                  description = ''
                    Overrides only the user-facing authorize endpoint (e.g. a per-brand login
                    host). Discovery, token exchange and refresh keep using `settings.oauth.issuerUrl`.
                    Leave unset to use the authorization_endpoint from discovery.
                  '';
                };
                scopes = mkOption {
                  type = str;
                  default = "openid email profile";
                  description = "OpenID Connect scopes.";
                };
                extraScopes = mkOption {
                  type = str;
                  default = "";
                  description = "Additional OpenID Connect scopes (urn:ietf:params:oauth:...).";
                };
                allowPrivateEndpoints = mkOption {
                  type = bool;
                  default = false;
                  description = ''
                    Allow OAuth discovery to resolve to private (RFC-1918 / loopback) addresses.
                    Off by default as an SSRF guard. Enable for split-DNS deployments where the
                    OAuth issuer's public hostname resolves to an internal IP from this server.
                  '';
                };
              };
              config = mkIf config.enabled { };
            };
            default = { };
            description = "OAuth / OpenID Connect. Options are prefixed with `oauth` and the `oauth` submodule is flattened, so `oauth.clientId` turns to `oauthClientId`.";
          };

          autoSsoEnabled = mkOption {
            type = bool;
            default = false;
            description = "Automatically redirect to SSO provider on load.";
          };

          sessionSecretFile = mkOption {
            type = nullOr (coercedTo path toString str);
            apply = v: if v != null then toString v else null;
            description = ''
              Path to a file containing the secret key for encrypting "Remember me" sessions and settings sync data.
              Required for both "Remember me" and settings sync features.
              Generate with: openssl rand -hex 32
            '';
          };

          settingsSyncEnabled = mkOption {
            type = bool;
            default = false;
            description = ''
              Enable server-side settings persistence (requires `settings.sessionSecretFile`).
              When enabled, user settings are encrypted and stored on the server,
              allowing them to sync across browsers and devices.
            '';
          };

          stalwartAdminAccess = mkOption {
            type = enum [
              "auto"
              "password"
              "off"
            ];
            default = "auto";
            description = ''
              What a Stalwart admin account grants in the Bulwark admin dashboard.

              auto     - Stalwart admins see the admin shield and are signed into /admin without the Bulwark admin password.
              password - Stalwart admins see the shield, but must enter the Bulwark admin password.
              off      - Stalwart admin status is ignored: no shield, and /admin is reachable only via /admin/login with the admin password.
            '';
          };

          logFormat = mkOption {
            type = enum [
              "text"
              "json"
            ];
            default = "text";
            description = "Log format: `text` (colored, human-readable) or `json` (structured, for log aggregation)";
          };
          logLevel = mkOption {
            type = enum [
              "error"
              "warn"
              "info"
              "debug"
            ];
            default = "info";
            description = "Log level: `error`, `warn`, `info`, or `debug`";
          };

          branding = mkOption {
            type = submodule {
              freeformType = format.type;

              options = brandingModule;
            };
            default = { };
            description = "Branding configuration. Check [upstream](https://github.com/bulwarkmail/webmail/blob/1.21.2/app/(main)/admin/_pages/branding.tsx#L35) for all available options.";
          };

          domainBranding = mkOption {
            type = attrsOf (submodule {
              freeformType = format.type;

              options = brandingModule;
            });
            default = { };
            description = ''
              When you serve the webmail on multiple hostnames, each hostname can override
              a subset of branding fields. Unset fields fall back to the global values.
              Match is on the request's Host (or X-Forwarded-Host) header.

              Use "*." to match any subdomain (e.g. "*.example.com"
              matches mail.example.com and any deeper subdomain, but NOT example.com).
              Exact matches always win over wildcards; the longest wildcard suffix wins
              among multiple wildcard matches.
            '';
          };

          extensionDirectoryUrl = mkOption {
            type = str;
            default = "https://extensions.bulwarkmail.org";
            description = "URL of the BulwarkMail extension directory for the admin marketplace.";
          };
        };
      };
      default = { };
      description = "Bulwark configuration. Check [upstream](https://github.com/bulwarkmail/webmail/blob/1.21.2/.env.example) for all available options, keys are written in camel case.";
    };

    pluginSigningKeyFile = mkOption {
      type = nullOr path;
      description = ''
        Path to a file containing an Ed25519 private key, which is used for signing plugins, so the browser can verify them.

        Generate with
        ```
        openssl genpkey -algorithm ed25519 -out plugin-signing.key
        ```
      '';
    };
    pluginSigningPQKeyFile = mkOption {
      type = nullOr path;
      description = ''
        Path to a file containing an ML-DSA-65 private key, which is used for signing plugins, so the browser can verify them.

        Generate with
        ```
        jo alg=mldsa65-ed25519 secretKey=$(openssl rand -base64 64 | tr -d '\n') > plugin-signing-pq.key
        ```
      '';
    };

    admin = mkOption {
      type = nullOr (submodule {
        freeformType = format.type;

        options = {
          passwordHashFile = mkOption {
            type = coercedTo path toString str;
            apply = v: if v != null then toString v else null;
            description = ''
              File containing the admin password hash

              Generate with
              ```
              SALT=$(openssl rand -hex 32)
              HASH64=$(openssl kdf \
                -kdfopt pass:"YOUR-PASSWORD" \
                -kdfopt hexsalt:$SALT \
                -keylen 64 -kdfopt n:16384 -kdfopt r:8 -kdfopt p:1 \
                -binary SCRYPT | base64)
              SALT64=$(echo $SALT | xxd -r -p | base64)

              echo "\$scrypt\$N=16384,r=8,p=1\$$SALT64\$$HASH64"
              ```
            '';
          };
          sessionTTL = mkOption {
            type = int;
            default = 3600;
            description = "Admin session lifetime in seconds";
          };
          trustedProxyDepth = mkOption {
            type = int;
            default = 1;
            description = "Number of `X-Forwarded-For` hops to trust when resolving the client IP for admin sessions and audit logs.";
          };
        };
      });
      default = null;
      description = "Bulwark Admin configuration";
    };

    policies = mkOption {
      type = submodule {
        freeformType = format.type;

        options = {
          features = mkOption {
            type = submodule {
              freeformType = format.type;
            };
            default = { };
            example = literalExpression ''
              sidebarAppsEnabled = true;
            '';
            description = "Enabled features. Check the `FEATURE_GATE_LABELS` [upstream](https://github.com/bulwarkmail/webmail/blob/1.21.2/app/(main)/admin/_pages/policy.tsx#L36) for all available features. Most are on per default, so you don’t need to manually enable them.";
          };
          restrictions = mkOption {
            type = submodule {
              freeformType = format.type;
            };
            default = { };
            example = literalExpression ''
              debugMode.hidden = true;
              deleteAction = {
                locked = true;
                value = "trash-and-read";
              };
            '';
            description = "Restricted settings. Check the `RESTRICTION_KEYS` [upstream](https://github.com/bulwarkmail/webmail/blob/1.21.2/lib/admin/restriction-keys.ts#L31) for all available restrictions.";
          };
          defaults = mkOption {
            type = submodule {
              freeformType = format.type;
            };
            default = { };
            example = literalExpression ''
              fontSize = "x-large";
            '';
            description = "Restricted settings. Check the [UNLOCKABLE_SETTING_KEYS](https://github.com/bulwarkmail/webmail/blob/1.21.2/lib/accessibility-settings.ts#L197) and [ACCESSIBILITY_ALLOWED](https://github.com/bulwarkmail/webmail/blob/1.21.2/lib/accessibility-settings.ts#L163) upstream for all available defaults.";
          };
          organisation = mkOption {
            type = submodule {
              freeformType = format.type;
            };
            default = { };
            example = literalExpression ''
              externalMail.senderLabel = true;
            '';
            description = "Organisation settings. Check the `OrganisationPolicy` [upstream](https://github.com/bulwarkmail/webmail/blob/1.21.2/lib/admin/organisation-policy.ts#L81) for all available settings.";
          };
          scopes = mkOption {
            type = listOf (submodule {
              freeformType = format.type;
            });
            default = [ ];
            example = literalExpression ''
              {
                id = "scope-example";
                label = "Example domain";
                match.domains = [ "example.com" ];
                policy.features.sidebarAppsEnabled = true;
              }
            '';
            description = "Policy scopes. Check the `PolicyScope` [upstream](https://github.com/bulwarkmail/webmail/blob/1.21.2/lib/admin/policy-scopes.ts#L35) for all available settings.";
          };

          pushRelays = mkOption {
            type = listOf (submodule {
              options = {
                label = mkOption {
                  type = str;
                  description = "Web Push relay name";
                };
                url = mkOption {
                  type = str;
                  description = "Web Push relay URL";
                };
                config = mkOption {
                  type = submodule {
                    freeformType = format.type;
                  };
                  default = { };
                  description = "Web Push relay configuration";
                };
              };
            });
            default = [ ];
            description = "List of Web Push relays the users can choose from.";
          };
          pushRelayUrl = mkOption {
            type = str;
            default = "";
            description = "Override the Web Push relay URL shown in user notification settings.";
          };
          pushRelayUrlLocked = mkOption {
            type = bool;
            default = false;
            description = "Whether the Web Push relay URL is locked.";
          };

          themePolicy =
            let
              builtinThemes = [
                "builtin-flat-fields"
                "builtin-qui"
                "builtin-nord"
                "builtin-catppuccin"
                "builtin-solarized"
                "builtin-roundcube-elastic"
                "builtin-aurora-glass"
              ];
            in
            {
              disabledBuiltinThemes = mkOption {
                type = listOf (enum builtinThemes);
                default = [ ];
                description = "Disabled builtin Themes";
              };
              disabledThemes = mkOption {
                type = listOf str;
                default = [ ];
                description = "Disabled Themes";
              };
              defaultThemeId = mkOption {
                type = nullOr (enum builtinThemes);
                description = "Theme applied when users have not chosen one.";
              };
              defaultColorMode = mkOption {
                type = nullOr (enum [
                  "light"
                  "dark"
                ]);
                description = "Color mode applied when users have not chosen one.";
              };
              lockColorMode = mkOption {
                type = bool;
                default = false;
                description = "Whether the color mode is locked.";
              };
            };

          forceEnabledPlugins = mkOption {
            type = listOf str;
            default = map (plugin: plugin.package.pluginName) (
              filter (plugin: plugin.forceEnabled) cfg.plugins
            );
            defaultText = literalExpression ''
              map (plugin: plugin.package.pluginName) (
                filter (plugin: plugin.forceEnabled) config.services.bulwark.plugins
              );
            '';
            description = "Force-enabled Plugins";
          };
          forceEnabledThemes = mkOption {
            type = listOf str;
            default = map (theme: theme.package.themeName) (filter (theme: theme.forceEnabled) cfg.themes);
            defaultText = literalExpression ''
              map (theme: theme.package.themeName) (
                filter (theme: theme.forceEnabled) config.services.bulwark.themes
              );
            '';
            description = "Force-enabled Themes";
          };
        };
      };
      default = { };
      description = "Bulwark Policy configuration";
    };

    plugins = mkOption {
      type = listOf (submodule {
        options = {
          package = mkOption {
            type = package;
            description = "Plugin package";
          };
          forceEnabled = mkOption {
            type = bool;
            default = false;
            description = "Whether this plugin is force-enabled (users cannot disable).";
          };
          config = mkOption {
            type = submodule {
              freeformType = format.type;
            };
            default = { };
            description = "Plugin configuration";
          };
        };
      });
      default = [ ];
      example = literalExpression ''
        with pkgs.bulwark-plugins; [
          {
            package = calendar-agenda;
          }
          {
            package = spam-score;
            forceEnabled = true;
          }
          {
            package = external-link-warning;
            config.trustedDomains = "example.com";
          }
        ] ++ [
          {
            package = mkBulwarkPlugin (finalAttrs: {
              pname = "gravatar";
              version = "1.3.1";
              src = fetchzip {
                url = "https://extensions.bulwarkmail.org/api/v1/bundle/$${finalAttrs.pname}/$${finalAttrs.version}";
                hash = "sha256-Rz+xgBw4mfQcdGvQnPLrrW5i4nDQYwMt5Y37gZ2WxyE=";
                extension = "zip";
                stripRoot = false;
              };
            });
          }
        ]
      '';
      description = "Additional plugins to be used.";
    };

    themes = mkOption {
      type = listOf (submodule {
        options = {
          package = mkOption {
            type = package;
            description = "Theme package";
          };
          forceEnabled = mkOption {
            type = bool;
            default = false;
            description = "Whether this theme is force-enabled (users cannot disable).";
          };
          config = mkOption {
            type = submodule {
              freeformType = format.type;
            };
            default = { };
            description = "Theme configuration";
          };
        };
      });
      default = [ ];
      example = literalExpression ''
        with pkgs.bulwark-themes; [
          {
            package = bolt;
            forceEnabled = true;
          }
        ] ++ [
          {
            package = mkBulwarkTheme (finalAttrs: {
              pname = "bolt";
              version = "1.0.0";
              src = fetchzip {
                url = "https://extensions.bulwarkmail.org/api/v1/bundle/bolt/$${finalAttrs.version}";
                hash = "sha256-KeaUzCQfL6Bnv4qzzts3KM41NdvcepBLSL0PD3U0PCo=";
                extension = "zip";
                stripRoot = false;
              };
            });
          }
        ]
      '';
      description = "Additional themes to be used.";
    };
  };

  config = mkIf cfg.enable {
    assertions = [
      {
        assertion = cfg.settings.jmapServerUrl != null || cfg.settings.allowCustomJmapEndpoint == true;
        message = ''
          <option>services.bulwark.settings.jmapServerUrl</option> needs to be set when <option>services.bulwark.settings.allowCustomJmapEndpoint</option> is `false`.
        '';
      }
      {
        assertion = cfg.settings.settingsSyncEnabled == false || cfg.settings.sessionSecretFile != null;
        message = ''
          <option>services.bulwark.settings.sessionSecretFile</option> needs to be set when <option>services.bulwark.settingsSyncEnabled</option> is `true`.
        '';
      }
      {
        assertion =
          !elem cfg.policies.themePolicy.defaultThemeId cfg.policies.themePolicy.disabledBuiltinThemes;
        message = ''
          The default theme specified in <option>services.bulwark.policies.themePolicy.defaultThemeId</option> cannot be disabled via <option>services.bulwark.policies.themePolicy.disabledBuiltinThemes</option>.
        '';
      }
      {
        assertion =
          cfg.policies.pushRelayUrl == ""
          || elem cfg.policies.pushRelayUrl (map (it: it.url) cfg.policies.pushRelays);
        message = ''
          The Web Push relay URL specified in <option>services.bulwark.policies.pushRelayUrl</option> must be empty or included in <option>services.bulwark.policies.pushRelays</option>.
        '';
      }
      {
        assertion =
          lib.lists.intersectLists cfg.policies.themePolicy.disabledThemes cfg.policies.forceEnabledThemes
          == [ ];
        message = ''
          The themes disabled via <option>services.bulwark.policies.themePolicy.disabledThemes</option> cannot be enabled at the same time through <option>services.bulwark.policies.forceEnabledThemes</option>.
        '';
      }
    ];

    systemd.services.bulwark = {
      description = "bulwark service";
      wantedBy = [ "multi-user.target" ];
      after = [
        "network-online.target"
      ];
      wants = [
        "network-online.target"
      ];

      preStart =
        let
          config-json = format.generate "config.json" (
            recursiveUpdate (filteredSettings // { setupComplete = true; }) credentials_systemd.settings
          );
          policy-json = format.generate "policy.json" (
            recursiveUpdate cfg.policies {
              features.pluginsEnabled = length cfg.plugins != 0;
              features.pluginsUploadEnabled = false;
              features.requirePluginApproval = true;
              features.userThemesEnabled = false;
            }
          );
          plugins = toString (
            pkgs.linkFarm "bulwark-plugins" (
              [
                {
                  name = "registry.json";
                  path = format.generate "registry.json" {
                    plugins = map (
                      plugin:
                      (trivial.importJSON "${plugin.package.outPath}/manifest.json")
                      // {
                        enabled = true;
                        forceEnabled = plugin.forceEnabled;
                      }
                    ) cfg.plugins;
                  };
                }
              ]
              ++ (map (plugin: {
                name = "${plugin.package.pluginName}.js";
                path = "${plugin.package.outPath}/index.js";
              }) cfg.plugins)
            )
          );
          plugin-config = toString (
            pkgs.linkFarm "bulwark-plugin-config" (
              map (plugin: {
                name = "${plugin.package.pluginName}.json";
                path = format.generate "${plugin.package.pluginName}.json" plugin.config;
              }) (filter (plugin: plugin.config != { }) cfg.plugins)
            )
          );
          themes = toString (
            pkgs.linkFarm "bulwark-themes" (
              [
                {
                  name = "registry.json";
                  path = format.generate "registry.json" {
                    themes = map (
                      theme:
                      (trivial.importJSON "${theme.package.outPath}/manifest.json")
                      // {
                        enabled = true;
                        forceEnabled = theme.forceEnabled;
                      }
                    ) cfg.themes;
                  };
                }
              ]
              ++ lib.lists.flatten (
                map (
                  theme:
                  [
                    {
                      name = "${theme.package.themeName}.css";
                      path = "${theme.package.outPath}/theme.css";
                    }
                  ]
                  ++ (optional (pathIsRegularFile "${theme.package.outPath}/skin.css") {
                    name = "${theme.package.themeName}.skin.css";
                    path = "${theme.package.outPath}/skin.css";
                  })
                ) cfg.themes
              )
            )
          );
          admin-json = format.generate "admin.json" (recursiveUpdate cfg.admin credentials_systemd.admin);
        in
        ''
          rm -rf ${cfg.admin_config_dir}
          mkdir ${cfg.admin_config_dir}
          cd ${cfg.admin_config_dir}

          ln -sf ${config-json} config.json
          ln -sf ${policy-json} policy.json
          ln -sf ${plugin-config} plugin-config
          ln -sf ${themes} themes
          cp --no-preserve=mode -r ${plugins} plugins
          ${if (cfg.admin != null) then "ln -sf ${admin-json} admin.json" else ""}

          # Create plugin signing keys
          ${
            if (cfg.pluginSigningKeyFile == null) then
              "${pkgs.openssl}/bin/openssl genpkey -algorithm ed25519 -out plugin-signing.key"
            else
              ""
          }
          ${
            if (cfg.pluginSigningPQKeyFile == null) then
              "${pkgs.jo}/bin/jo alg=mldsa65-ed25519 secretKey=$(${pkgs.openssl}/bin/openssl rand -base64 64 | tr -d '\n') > plugin-signing-pq.key"
            else
              ""
          }

          # Create plugin signatures
          cd plugins

          ${
            let
              pluginSigningKeyFile =
                if (cfg.pluginSigningKeyFile == null) then "../plugin-signing.key" else cfg.pluginSigningKeyFile;
            in
            concatStringsSep "\n" (
              map (
                plugin:
                "${pkgs.openssl}/bin/openssl pkeyutl -sign -inkey ${pluginSigningKeyFile} -out - -rawin -in ${plugin.package.pluginName}.js | base64 -w 0 > ${plugin.package.pluginName}.sig"
              ) cfg.plugins
            )
          }

          ${
            let
              pluginSigningPQKeyFile =
                if (cfg.pluginSigningPQKeyFile == null) then
                  "../plugin-signing-pq.key"
                else
                  cfg.pluginSigningPQKeyFile;
            in
            concatStringsSep "\n" (
              map (
                plugin:
                let
                  statement_template = {
                    tier = null;
                    permissions = [ ];
                    httpOrigins = [ ];
                    apiPostPaths = [ ];
                    frameOrigins = [ ];
                    credentials = null;
                  };
                  # Bundle hash is set by the Python script
                  statement =
                    let
                      statement_unsorted =
                        statement_template
                        // (filterAttrs (
                          n: _:
                          elem n [
                            "id"
                            "version"
                            "tier"
                            "permissions"
                            "httpOrigins"
                            "apiPostPaths"
                            "frameOrigins"
                            "credentials"
                          ]
                        ) (trivial.importJSON "${plugin.package.outPath}/manifest.json"));
                    in
                    {
                      inherit (statement_unsorted)
                        id
                        version
                        tier
                        credentials
                        ;
                      permissions = naturalSort statement_unsorted.permissions;
                      httpOrigins = naturalSort statement_unsorted.httpOrigins;
                      apiPostPaths = naturalSort statement_unsorted.apiPostPaths;
                      frameOrigins = naturalSort statement_unsorted.frameOrigins;
                    };
                  plugin_statement_signer = pkgs.writeScript "plugin-statement-signer.py" ''
                    #! ${pkgs.python3.withPackages (ps: [ ps.cryptography ])}/bin/python
                    import base64, hashlib, json, sys
                    from cryptography.hazmat.primitives.asymmetric.mldsa import MLDSA65PrivateKey
                    from cryptography.hazmat.primitives.asymmetric.ed25519 import Ed25519PrivateKey

                    PREFIX = b"CompositeAlgorithmSignatures2025"
                    CONTEXT = b"COMPSIG-MLDSA65-Ed25519-SHA512"

                    def sign_plugin_statement(key: str, statement: str) -> str:
                      key_bin = base64.b64decode(key)

                      key_mldsa = MLDSA65PrivateKey.from_seed_bytes(key_bin[:32])
                      key_ed = Ed25519PrivateKey.from_private_bytes(key_bin[32:])

                      message_context = b"bulwark-plugin-bundle-v1"
                      message = PREFIX + CONTEXT + len(message_context).to_bytes() + message_context + hashlib.sha512(statement.encode()).digest()

                      signature_mldsa = key_mldsa.sign(message, CONTEXT)
                      signature_ed = key_ed.sign(message)

                      return base64.b64encode(signature_mldsa + signature_ed).decode()

                    with open(sys.argv[1], "r") as key_file:
                      key = json.load(key_file)["secretKey"]

                      with open("statement", "r") as statement_file:
                        statement = statement_file.read().rstrip()

                        print(json.dumps({"alg": "mldsa65-ed25519", "statement": statement, "signature": sign_plugin_statement(key, statement.replace('"', '\"'))}))
                  '';
                in
                ''
                  bundleHash=$(sha256sum ${plugin.package.outPath}/index.js | cut -d " " -f 1)
                  echo ${escapeShellArg (toString (lib.toJSON statement))} | ${pkgs.jq}/bin/jq -c --arg bundleHash "$bundleHash" '{id, version, "bundleHash": $bundleHash, tier, permissions, httpOrigins, apiPostPaths, frameOrigins, credentials}' > statement
                  ${plugin_statement_signer} ${pluginSigningPQKeyFile} > ${plugin.package.pluginName}.sig.json
                  rm statement
                ''
              ) cfg.plugins
            )
          }
        '';

      serviceConfig = {
        ExecStart = lib.getExe cfg.package;
        DynamicUser = true;

        AmbientCapabilities = [ "CAP_NET_BIND_SERVICE" ];
        StateDirectory = "bulwark";
        BindReadOnlyPaths = [
          "/nix/store"
        ];
        CapabilityBoundingSet = [ "CAP_NET_BIND_SERVICE" ];
        DevicePolicy = "closed";
        LoadCredential = loadCredentials (flatten credentials);
        LockPersonality = true;
        MemoryDenyWriteExecute = false; # Does not work with node
        PrivateDevices = true;
        PrivateUsers = false; # Incompatible with CAP_NET_BIND_SERVICE
        PrivateMounts = true;
        PrivateTmp = true;
        ProcSubset = "pid";
        ProtectClock = true;
        ProtectHome = true;
        ProtectHostname = true;
        ProtectControlGroups = true;
        ProtectKernelLogs = true;
        ProtectKernelModules = true;
        ProtectKernelTunables = true;
        ProtectProc = "invisible";
        RemoveIPC = true;
        RestrictAddressFamilies = [
          "AF_INET"
          "AF_INET6"
        ];
        RestrictNamespaces = true;
        RestrictRealtime = true;
        RestrictSUIDSGID = true;
        SystemCallArchitectures = "native";
        SystemCallFilter = [
          "@system-service"
          "~@privileged"
          "~@resources"
        ];
      };

      environment = {
        ADMIN_CONFIG_DIR = cfg.admin_config_dir;
        ADMIN_CONFIG_READONLY = "true";

        HOSTNAME = cfg.hostname;
        PORT = toString cfg.port;
        PLUGIN_SECRETS_DIR = cfg.plugin_secrets_dir;
        ADMIN_STATE_DIR = cfg.admin_state_dir;
        VERSION_CHECK_DATA_DIR = cfg.version_check_data_dir;
        # Read (and created) even with telemetry off to resolve consent state;
        # otherwise falls back to <package>/data/telemetry in the store.
        TELEMETRY_DATA_DIR = cfg.telemetry.data_dir;
        BULWARK_UPDATE_CHECK = if cfg.updateCheck.enabled then "on" else "off";
        BULWARK_TELEMETRY = if cfg.telemetry.enabled then "on" else "off";
      }
      // optionalAttrs cfg.settings.settingsSyncEnabled {
        SETTINGS_DATA_DIR = cfg.settings_data_dir;
      }
      // optionalAttrs (cfg.admin != null) {
        ADMIN_SESSION_TTL = toString cfg.admin.sessionTTL;
        TRUSTED_PROXY_DEPTH = toString cfg.admin.trustedProxyDepth;
      }
      // optionalAttrs cfg.updateCheck.enabled {
        BULWARK_UPDATE_CHECK_URL = cfg.updateCheck.url;
      }
      // optionalAttrs (cfg.pluginSigningKeyFile != null) {
        PLUGIN_SIGNING_KEY_FILE = cfg.pluginSigningKeyFile;
      }
      // optionalAttrs (cfg.pluginSigningPQKeyFile != null) {
        PLUGIN_SIGNING_PQ_KEY_FILE = cfg.pluginSigningPQKeyFile;
      };
    };
  };

  meta.maintainers = with lib.maintainers; [ Cameo007 ];
}
