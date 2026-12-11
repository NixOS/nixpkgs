{
  config,
  lib,
  pkgs,
  ...
}:
let
  inherit (lib)
    mkEnableOption
    mkIf
    mkOption
    mkPackageOption
    types
    ;
  inherit (lib.attrsets) filterAttrsRecursive;
  cfg = config.services.headplane;
  settingsFormat = pkgs.formats.yaml { };
  filterSettings = lib.converge (
    filterAttrsRecursive (
      _: v:
      !lib.elem v [
        { }
        null
      ]
    )
  );
  agentSettings = cfg.settings.integration.agent;
  settings = cfg.settings // {
    integration = cfg.settings.integration // {
<<<<<<< HEAD
<<<<<<< HEAD
      agent = if agentSettings == null || !agentSettings.enabled then null else agentSettings;
=======
<<<<<<< HEAD
<<<<<<< HEAD
      agent = if agentSettings == null || !agentSettings.enabled then null else agentSettings;
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
      # The agent only matters when enabled; drop it otherwise so it does not
      # leak a disabled block into the generated config.
      agent = lib.optionalAttrs agentSettings.enabled agentSettings;
    };
    # OIDC leaves (issuer, client_id, ...) have no default, so only include the
    # block when OIDC is actually enabled; otherwise forcing the config would
    # error on the undefined required leaves.
    oidc = lib.optionalAttrs cfg.settings.oidc.enabled cfg.settings.oidc;
    # proxy_auth only matters when enabled; drop it otherwise so it does not
    # leak a disabled block into the generated config.
    server = cfg.settings.server // {
      proxy_auth = lib.optionalAttrs cfg.settings.server.proxy_auth.enabled cfg.settings.server.proxy_auth;
<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
      agent = if agentSettings == null || !agentSettings.enabled then null else agentSettings;
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    };
  };
  settingsFile = settingsFormat.generate "headplane-config.yaml" (filterSettings settings);
in
{
  options.services.headplane = {
    enable = mkEnableOption "Headplane";
    package = mkPackageOption pkgs "headplane" { };

    agent.package = mkPackageOption pkgs "headplane-agent" { };

    debug = mkEnableOption "debug logging";

    settings = mkOption {
      description = ''
        Headplane configuration options. Generates a YAML config file.
        See <https://github.com/tale/headplane/blob/main/config.example.yaml>.
      '';
      type = types.submodule {
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
<<<<<<< HEAD
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
        options = {
          server = mkOption {
            type = types.submodule {
              options = {
                host = mkOption {
                  type = types.str;
                  default = "127.0.0.1";
                  description = "The host address to bind to.";
                  example = "0.0.0.0";
                };

                port = mkOption {
                  type = types.port;
                  default = 3000;
                  description = "The port to listen on.";
                };

                base_url = mkOption {
                  type = types.nullOr types.str;
                  default = null;
                  description = ''
                    The base URL for Headplane. Used for OIDC redirect callback URL
                    detection. Should not include the dashboard prefix (/admin).
                  '';
                  example = "https://headplane.example.com";
                };

                cookie_secret_path = mkOption {
                  type = types.nullOr types.path;
                  default = null;
                  description = ''
                    Path to a file containing the cookie secret.
                    The secret must be exactly 32 characters long.
                  '';
                  example = lib.literalExpression "config.sops.secrets.headplane_cookie.path";
                };

                cookie_secure = mkOption {
                  type = types.bool;
                  default = true;
                  description = ''
                    Should the cookies only work over HTTPS?
                    Set to false if running via HTTP without a proxy.
                    Recommended to be true in production.
                  '';
                };

                cookie_max_age = mkOption {
                  type = types.ints.positive;
                  default = 86400;
                  description = "The maximum age of the session cookie in seconds.";
                };

                cookie_domain = mkOption {
                  type = types.nullOr types.str;
                  default = null;
                  description = ''
                    Restrict the cookie to a specific domain.
                    This may not work as expected if not using a reverse proxy.
                  '';
                  example = "example.com";
                };

                data_path = mkOption {
                  type = types.path;
                  default = "/var/lib/headplane";
                  description = ''
                    The path to persist Headplane specific data.
                    All data going forward is stored in this directory, including the internal database and any cache related files.
                  '';
                  example = "/var/lib/headplane";
                };

                proxy_auth = mkOption {
                  type = types.nullOr (
                    types.submodule {
                      options = {
                        enabled = mkEnableOption ''
                          delegating Headplane authentication to a trusted reverse proxy
                          instead of logging in through Headplane directly. Identity
                          headers are only trusted on requests whose client IP matches
                          `allowed_cidrs`; all Headscale API calls then use
                          `headscale.api_key_path`
                        '';

                        allowed_cidrs = mkOption {
                          type = types.listOf types.str;
                          default = [
                            "127.0.0.1/32"
                            "::1/128"
                          ];
                          description = ''
                            Client CIDRs allowed to authenticate via the configured proxy
                            headers.
                          '';
                          example = [ "10.0.0.0/8" ];
                        };

                        trusted_proxy_cidrs = mkOption {
                          type = types.listOf types.str;
                          default = [
                            "127.0.0.1/32"
                            "::1/128"
                          ];
                          description = ''
                            Direct proxy CIDRs trusted to supply `ip_header`.
                          '';
                          example = [ "127.0.0.1/32" ];
                        };

                        ip_header = mkOption {
                          type = types.nullOr types.str;
                          default = null;
                          description = ''
                            Header containing the original client IP, such as
                            `X-Forwarded-For` or `X-Real-IP`. Only read when the direct
                            socket peer matches `trusted_proxy_cidrs`.
                          '';
                          example = "X-Forwarded-For";
                        };

                        user_header = mkOption {
                          type = types.str;
                          default = "Remote-User";
                          description = ''
                            Header containing the stable authenticated user identity.
                          '';
                          example = "Remote-User";
                        };

                        email_header = mkOption {
                          type = types.nullOr types.str;
                          default = null;
                          description = "Optional header containing the authenticated user's email address.";
                          example = "Remote-Email";
                        };

                        name_header = mkOption {
                          type = types.nullOr types.str;
                          default = null;
                          description = "Optional header containing the authenticated user's display name.";
                          example = "Remote-Name";
                        };

                        picture_header = mkOption {
                          type = types.nullOr types.str;
                          default = null;
                          description = "Optional header containing the authenticated user's profile picture URL.";
                          example = "Remote-Picture";
                        };
                      };
                    }
                  );
                  default = null;
                  description = ''
                    Delegate Headplane authentication to a trusted reverse proxy. See the
                    upstream [Proxy Authentication docs](https://github.com/tale/headplane/blob/main/docs/features/proxy-auth.md).
                  '';
                };

              };
            };
            default = { };
            description = "Server configuration for Headplane web application.";
          };

          headscale = mkOption {
            type = types.submodule {
              options = {
                api_key_path = mkOption {
                  type = types.nullOr types.path;
                  default = null;
                  description = ''
                    Path to a file containing a Headscale API key.
                    This is required for OIDC authentication aswell for the Headplane agent.
                  '';
                  example = lib.literalExpression "config.sops.secrets.headplane_pre_authkey.path";
                };

                url = mkOption {
                  type = types.str;
                  default = "http://127.0.0.1:${toString config.services.headscale.port}";
                  defaultText = lib.literalExpression "http://127.0.0.1:\${toString config.services.headscale.port}";
                  description = ''
                    The URL to your Headscale instance.
                    All API requests are routed through this URL.
                    THIS IS NOT the gRPC endpoint, but the HTTP endpoint.
                    IMPORTANT: If you are using TLS this MUST be set to `https://`.
                  '';
                  example = "https://headscale.example.com";
                };

                tls_cert_path = mkOption {
                  type = types.nullOr types.path;
                  default = null;
                  description = ''
                    Path to a file containing the TLS certificate.
                  '';
                  example = lib.literalExpression "config.sops.secrets.tls_cert.path";
                };

                public_url = mkOption {
                  type = types.nullOr types.str;
                  default = config.services.headscale.settings.server_url;
                  defaultText = lib.literalExpression "config.services.headscale.settings.server_url";
                  description = "Public URL if different. This affects certain parts of the web UI.";
                  example = "https://headscale.example.com";
                };

                config_path = mkOption {
                  type = types.nullOr types.path;
                  default = "${config.services.headscale.configFile}";
                  defaultText = lib.literalExpression "config.services.headscale.configFile";
                  description = ''
                    Path to the Headscale configuration file.
                    This is optional, but HIGHLY recommended for the best experience.
                    If this is read only, Headplane will show your configuration settings
                    in the Web UI, but they cannot be changed.
                  '';
                  example = "/etc/headscale/config.yaml";
                };

                config_strict = mkEnableOption ''
                  Headplane internally validates the Headscale configuration
                  to ensure that it changes the configuration in a safe way.
                  Disabled by default because it clashes with how the Headplane works in NixOS.
                '';

                dns_records_path = mkOption {
                  type = types.nullOr types.path;
                  default = null;
                  description = ''
                    If you are using `dns.extra_records_path` in your Headscale configuration, you need to set this to the path for Headplane to be able to read the DNS records.
                    Ensure that the file is both readable and writable by the Headplane process.
                    When using this, Headplane will no longer need to automatically restart Headscale for DNS record changes.
                  '';
                  example = "/var/lib/headplane/extra_records.json";
                };
              };
            };
            default = { };
            description = "Headscale specific settings for Headplane integration.";
          };

          integration = mkOption {
            type = types.submodule {
              options = {
                agent = mkOption {
                  type = types.nullOr (
                    types.submodule {
                      options = {
                        enabled = mkOption {
                          type = types.bool;
                          default = false;
                          description = ''
                            The Headplane agent allows retrieving information about nodes.
                            This allows the UI to display version, OS, and connectivity data.
                            You will see the Headplane agent in your Tailnet as a node when it connects.
                          '';
                        };

                        executable_path = mkOption {
                          type = types.path;
                          readOnly = true;
                          default = "${cfg.agent.package}/bin/hp_agent";
                          defaultText = lib.literalExpression ''"''${config.services.headplane.agent.package}/bin/hp_agent"'';
                          description = ''
                            Path to the headplane agent binary.
                          '';
                        };

                        host_name = mkOption {
                          type = types.str;
                          default = "headplane-agent";
                          description = "Optionally change the name of the agent in the Tailnet.";
                        };

                        cache_ttl = mkOption {
                          type = types.ints.positive;
                          default = 180000;
                          description = ''
                            How long to cache agent information (in milliseconds).
                            If you want data to update faster, reduce the TTL, but this will increase the frequency of requests to Headscale.
                          '';
                        };

                        work_dir = mkOption {
                          type = types.path;
                          default = "/var/lib/headplane/agent";
                          description = ''
                            Do not change this unless you are running a custom deployment.
                            The work_dir represents where the agent will store its data to be able to automatically reauthenticate with your Tailnet.
                            It needs to be writable by the user running the Headplane process.
                          '';
                        };
                      };
                    }
                  );
                  default = null;
                  description = "Agent configuration for the Headplane agent.";
                };

                proc = mkOption {
                  type = types.submodule {
                    options = {
                      enabled = mkOption {
                        type = types.bool;
                        default = true;
                        description = ''
                          Enable "Native" integration that works when Headscale and
                          Headplane are running outside of a container. There is no additional
                          configuration, but you need to ensure that the Headplane process
                          can terminate the Headscale process.
                        '';
                      };
                    };
                  };
                  default = { };
                  description = "Native process integration settings.";
                };
              };
            };
            default = { };
            description = "Integration configurations for Headplane to interact with Headscale.";
          };

          oidc = mkOption {
            type = types.nullOr (
              types.submodule {
                options = {
                  enabled = mkOption {
                    type = types.bool;
                    default = true;
                    description = ''
                      Explicitly control OIDC availability.
                      Set to false to define OIDC config without enabling it.
                    '';
                  };

                  issuer = mkOption {
                    type = types.str;
                    description = "URL to OpenID issuer.";
                    example = "https://provider.example.com/issuer-url";
                  };

                  client_id = mkOption {
                    type = types.str;
                    description = "The client ID for the OIDC client.";
                    example = "your-client-id";
                  };

                  client_secret_path = mkOption {
                    type = types.nullOr types.path;
                    default = null;
                    description = ''
                      Path to a file containing the OIDC client secret.
                    '';
                    example = lib.literalExpression "config.sops.secrets.oidc_client_secret.path";
                  };

                  disable_api_key_login = mkOption {
                    type = types.bool;
                    default = false;
                    description = "Whether to disable API key login.";
                  };

                  token_endpoint_auth_method = mkOption {
                    type = types.nullOr (
                      types.enum [
                        "client_secret_post"
                        "client_secret_basic"
                        "client_secret_jwt"
                      ]
                    );
                    default = null;
                    description = ''
                      The token endpoint authentication method.
                      If not set, Headplane will auto-detect the best method
                      and fall back to client_secret_basic.
                    '';
                  };

                  use_pkce = mkOption {
                    type = types.bool;
                    default = false;
                    description = ''
                      Whether to use PKCE when authenticating users.
                      Your OIDC provider must support PKCE and it must be enabled on the client.
                    '';
                  };

                  profile_picture_source = mkOption {
                    type = types.enum [
                      "oidc"
                      "gravatar"
                    ];
                    default = "oidc";
                    description = "Source for user profile pictures.";
                  };

                  scope = mkOption {
                    type = types.str;
                    default = "openid email profile";
                    description = "OIDC scope to request.";
                  };

                  extra_params = mkOption {
                    type = types.nullOr (types.attrsOf types.str);
                    default = null;
                    description = "Extra parameters to send to the OIDC provider.";
                    example = {
                      prompt = "consent";
                    };
                  };

                  authorization_endpoint = mkOption {
                    type = types.nullOr types.str;
                    default = null;
                    description = "Custom authorization endpoint URL.";
                    example = "https://provider.example.com/authorize";
                  };

                  token_endpoint = mkOption {
                    type = types.nullOr types.str;
                    default = null;
                    description = "Custom token endpoint URL.";
                    example = "https://provider.example.com/token";
                  };

                  userinfo_endpoint = mkOption {
                    type = types.nullOr types.str;
                    default = null;
                    description = "Custom userinfo endpoint URL.";
                    example = "https://provider.example.com/userinfo";
                  };
                };
              }
            );
            default = null;
            description = "OIDC Configuration for authentication.";
<<<<<<< HEAD
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
        freeformType = settingsFormat.type;
        options = {
          # Server configuration for Headplane web application.
          server = {
            host = mkOption {
              type = types.str;
              default = "127.0.0.1";
              description = "The host address to bind to.";
              example = "0.0.0.0";
            };

            port = mkOption {
              type = types.port;
              default = 3000;
              description = "The port to listen on.";
            };

            base_url = mkOption {
              type = types.nullOr types.str;
              default = null;
              description = ''
                The base URL for Headplane. Used for OIDC redirect callback URL
                detection. Should not include the dashboard prefix (/admin).
              '';
              example = "https://headplane.example.com";
            };

            cookie_secret_path = mkOption {
              type = types.nullOr types.path;
              default = null;
              description = ''
                Path to a file containing the cookie secret.
                The secret must be exactly 32 characters long.
              '';
              example = lib.literalExpression "config.sops.secrets.headplane_cookie.path";
            };

            cookie_secure = mkOption {
              type = types.bool;
              default = true;
              description = ''
                Should the cookies only work over HTTPS?
                Set to false if running via HTTP without a proxy.
                Recommended to be true in production.
              '';
            };

            cookie_max_age = mkOption {
              type = types.ints.positive;
              default = 86400;
              description = "The maximum age of the session cookie in seconds.";
            };

            cookie_domain = mkOption {
              type = types.nullOr types.str;
              default = null;
              description = ''
                Restrict the cookie to a specific domain.
                This may not work as expected if not using a reverse proxy.
              '';
              example = "example.com";
            };

            data_path = mkOption {
              type = types.path;
              default = "/var/lib/headplane";
              description = ''
                The path to persist Headplane specific data.
                All data going forward is stored in this directory, including the internal database and any cache related files.
              '';
              example = "/var/lib/headplane";
            };

            proxy_auth = {
              enabled = mkEnableOption ''
                delegating Headplane authentication to a trusted reverse proxy
                instead of logging in through Headplane directly. Identity
                headers are only trusted on requests whose client IP matches
                `allowed_cidrs`; all Headscale API calls then use
                `headscale.api_key_path`
              '';

              allowed_cidrs = mkOption {
                type = types.listOf types.str;
                default = [
                  "127.0.0.1/32"
                  "::1/128"
                ];
                description = ''
                  Client CIDRs allowed to authenticate via the configured proxy
                  headers.
                '';
                example = [ "10.0.0.0/8" ];
              };

              trusted_proxy_cidrs = mkOption {
                type = types.listOf types.str;
                default = [
                  "127.0.0.1/32"
                  "::1/128"
                ];
                description = ''
                  Direct proxy CIDRs trusted to supply `ip_header`.
                '';
                example = [ "127.0.0.1/32" ];
              };

              ip_header = mkOption {
                type = types.nullOr types.str;
                default = null;
                description = ''
                  Header containing the original client IP, such as
                  `X-Forwarded-For` or `X-Real-IP`. Only read when the direct
                  socket peer matches `trusted_proxy_cidrs`.
                '';
                example = "X-Forwarded-For";
              };

              user_header = mkOption {
                type = types.str;
                default = "Remote-User";
                description = ''
                  Header containing the stable authenticated user identity.
                '';
                example = "Remote-User";
              };

              email_header = mkOption {
                type = types.nullOr types.str;
                default = null;
                description = "Optional header containing the authenticated user's email address.";
                example = "Remote-Email";
              };

              name_header = mkOption {
                type = types.nullOr types.str;
                default = null;
                description = "Optional header containing the authenticated user's display name.";
                example = "Remote-Name";
              };

              picture_header = mkOption {
                type = types.nullOr types.str;
                default = null;
                description = "Optional header containing the authenticated user's profile picture URL.";
                example = "Remote-Picture";
              };
            };
          };

          # Headscale specific settings for Headplane integration.
          headscale = {
            api_key_path = mkOption {
              type = types.nullOr types.path;
              default = null;
              description = ''
                Path to a file containing a Headscale API key.
                This is required for OIDC authentication aswell for the Headplane agent.
              '';
              example = lib.literalExpression "config.sops.secrets.headplane_pre_authkey.path";
            };

            url = mkOption {
              type = types.str;
              default = "http://127.0.0.1:${toString config.services.headscale.port}";
              defaultText = lib.literalExpression "http://127.0.0.1:\${toString config.services.headscale.port}";
              description = ''
                The URL to your Headscale instance.
                All API requests are routed through this URL.
                THIS IS NOT the gRPC endpoint, but the HTTP endpoint.
                IMPORTANT: If you are using TLS this MUST be set to `https://`.
              '';
              example = "https://headscale.example.com";
            };

            tls_cert_path = mkOption {
              type = types.nullOr types.path;
              default = null;
              description = ''
                Path to a file containing the TLS certificate.
              '';
              example = lib.literalExpression "config.sops.secrets.tls_cert.path";
            };

            public_url = mkOption {
              type = types.nullOr types.str;
              default = config.services.headscale.settings.server_url;
              defaultText = lib.literalExpression "config.services.headscale.settings.server_url";
              description = "Public URL if different. This affects certain parts of the web UI.";
              example = "https://headscale.example.com";
            };

            config_path = mkOption {
              type = types.nullOr types.path;
              default = "${config.services.headscale.configFile}";
              defaultText = lib.literalExpression "config.services.headscale.configFile";
              description = ''
                Path to the Headscale configuration file.
                This is optional, but HIGHLY recommended for the best experience.
                If this is read only, Headplane will show your configuration settings
                in the Web UI, but they cannot be changed.
              '';
              example = "/etc/headscale/config.yaml";
            };

            config_strict = mkEnableOption ''
              Headplane internally validates the Headscale configuration
              to ensure that it changes the configuration in a safe way.
              Disabled by default because it clashes with how the Headplane works in NixOS.
            '';

            dns_records_path = mkOption {
              type = types.nullOr types.path;
              default = null;
              description = ''
                If you are using `dns.extra_records_path` in your Headscale configuration, you need to set this to the path for Headplane to be able to read the DNS records.
                Ensure that the file is both readable and writable by the Headplane process.
                When using this, Headplane will no longer need to automatically restart Headscale for DNS record changes.
              '';
              example = "/var/lib/headplane/extra_records.json";
            };
          };

          # Integration configurations for Headplane to interact with Headscale.
          integration = {
            agent = {
              enabled = mkOption {
                type = types.bool;
                default = false;
                description = ''
                  The Headplane agent allows retrieving information about nodes.
                  This allows the UI to display version, OS, and connectivity data.
                  You will see the Headplane agent in your Tailnet as a node when it connects.
                '';
              };

              executable_path = mkOption {
                type = types.path;
                readOnly = true;
                default = "${cfg.agent.package}/bin/hp_agent";
                defaultText = lib.literalExpression ''"''${config.services.headplane.agent.package}/bin/hp_agent"'';
                description = ''
                  Path to the headplane agent binary.
                '';
              };

              host_name = mkOption {
                type = types.str;
                default = "headplane-agent";
                description = "Optionally change the name of the agent in the Tailnet.";
              };

              cache_ttl = mkOption {
                type = types.ints.positive;
                default = 180000;
                description = ''
                  How long to cache agent information (in milliseconds).
                  If you want data to update faster, reduce the TTL, but this will increase the frequency of requests to Headscale.
                '';
              };

              work_dir = mkOption {
                type = types.path;
                default = "/var/lib/headplane/agent";
                description = ''
                  Do not change this unless you are running a custom deployment.
                  The work_dir represents where the agent will store its data to be able to automatically reauthenticate with your Tailnet.
                  It needs to be writable by the user running the Headplane process.
                '';
              };
            };

            proc = {
              enabled = mkOption {
                type = types.bool;
                default = true;
                description = ''
                  Enable "Native" integration that works when Headscale and
                  Headplane are running outside of a container. There is no additional
                  configuration, but you need to ensure that the Headplane process
                  can terminate the Headscale process.
                '';
              };
            };
          };

          oidc = {
            enabled = mkOption {
              type = types.bool;
              default = false;
              description = ''
                Explicitly control OIDC availability.
                Set to false to define OIDC config without enabling it.
              '';
            };

            issuer = mkOption {
              type = types.str;
              description = "URL to OpenID issuer.";
              example = "https://provider.example.com/issuer-url";
            };

            client_id = mkOption {
              type = types.str;
              description = "The client ID for the OIDC client.";
              example = "your-client-id";
            };

            client_secret_path = mkOption {
              type = types.nullOr types.path;
              default = null;
              description = ''
                Path to a file containing the OIDC client secret.
              '';
              example = lib.literalExpression "config.sops.secrets.oidc_client_secret.path";
            };

            disable_api_key_login = mkOption {
              type = types.bool;
              default = false;
              description = "Whether to disable API key login.";
            };

            token_endpoint_auth_method = mkOption {
              type = types.nullOr (
                types.enum [
                  "client_secret_post"
                  "client_secret_basic"
                  "client_secret_jwt"
                ]
              );
              default = null;
              description = ''
                The token endpoint authentication method.
                If not set, Headplane will auto-detect the best method
                and fall back to client_secret_basic.
              '';
            };

            use_pkce = mkOption {
              type = types.bool;
              default = false;
              description = ''
                Whether to use PKCE when authenticating users.
                Your OIDC provider must support PKCE and it must be enabled on the client.
              '';
            };

            profile_picture_source = mkOption {
              type = types.enum [
                "oidc"
                "gravatar"
              ];
              default = "oidc";
              description = "Source for user profile pictures.";
            };

            scope = mkOption {
              type = types.str;
              default = "openid email profile";
              description = "OIDC scope to request.";
            };

            extra_params = mkOption {
              type = types.nullOr (types.attrsOf types.str);
              default = null;
              description = "Extra parameters to send to the OIDC provider.";
              example = {
                prompt = "consent";
              };
            };

            authorization_endpoint = mkOption {
              type = types.nullOr types.str;
              default = null;
              description = "Custom authorization endpoint URL.";
              example = "https://provider.example.com/authorize";
            };

            token_endpoint = mkOption {
              type = types.nullOr types.str;
              default = null;
              description = "Custom token endpoint URL.";
              example = "https://provider.example.com/token";
            };

            userinfo_endpoint = mkOption {
              type = types.nullOr types.str;
              default = null;
              description = "Custom userinfo endpoint URL.";
              example = "https://provider.example.com/userinfo";
            };
<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
        options = {
          server = mkOption {
            type = types.submodule {
              options = {
                host = mkOption {
                  type = types.str;
                  default = "127.0.0.1";
                  description = "The host address to bind to.";
                  example = "0.0.0.0";
                };

                port = mkOption {
                  type = types.port;
                  default = 3000;
                  description = "The port to listen on.";
                };

                base_url = mkOption {
                  type = types.nullOr types.str;
                  default = null;
                  description = ''
                    The base URL for Headplane. Used for OIDC redirect callback URL
                    detection. Should not include the dashboard prefix (/admin).
                  '';
                  example = "https://headplane.example.com";
                };

                cookie_secret_path = mkOption {
                  type = types.nullOr types.path;
                  default = null;
                  description = ''
                    Path to a file containing the cookie secret.
                    The secret must be exactly 32 characters long.
                  '';
                  example = lib.literalExpression "config.sops.secrets.headplane_cookie.path";
                };

                cookie_secure = mkOption {
                  type = types.bool;
                  default = true;
                  description = ''
                    Should the cookies only work over HTTPS?
                    Set to false if running via HTTP without a proxy.
                    Recommended to be true in production.
                  '';
                };

                cookie_max_age = mkOption {
                  type = types.ints.positive;
                  default = 86400;
                  description = "The maximum age of the session cookie in seconds.";
                };

                cookie_domain = mkOption {
                  type = types.nullOr types.str;
                  default = null;
                  description = ''
                    Restrict the cookie to a specific domain.
                    This may not work as expected if not using a reverse proxy.
                  '';
                  example = "example.com";
                };

                data_path = mkOption {
                  type = types.path;
                  default = "/var/lib/headplane";
                  description = ''
                    The path to persist Headplane specific data.
                    All data going forward is stored in this directory, including the internal database and any cache related files.
                  '';
                  example = "/var/lib/headplane";
                };

                proxy_auth = mkOption {
                  type = types.nullOr (
                    types.submodule {
                      options = {
                        enabled = mkEnableOption ''
                          delegating Headplane authentication to a trusted reverse proxy
                          instead of logging in through Headplane directly. Identity
                          headers are only trusted on requests whose client IP matches
                          `allowed_cidrs`; all Headscale API calls then use
                          `headscale.api_key_path`
                        '';

                        allowed_cidrs = mkOption {
                          type = types.listOf types.str;
                          default = [
                            "127.0.0.1/32"
                            "::1/128"
                          ];
                          description = ''
                            Client CIDRs allowed to authenticate via the configured proxy
                            headers.
                          '';
                          example = [ "10.0.0.0/8" ];
                        };

                        trusted_proxy_cidrs = mkOption {
                          type = types.listOf types.str;
                          default = [
                            "127.0.0.1/32"
                            "::1/128"
                          ];
                          description = ''
                            Direct proxy CIDRs trusted to supply `ip_header`.
                          '';
                          example = [ "127.0.0.1/32" ];
                        };

                        ip_header = mkOption {
                          type = types.nullOr types.str;
                          default = null;
                          description = ''
                            Header containing the original client IP, such as
                            `X-Forwarded-For` or `X-Real-IP`. Only read when the direct
                            socket peer matches `trusted_proxy_cidrs`.
                          '';
                          example = "X-Forwarded-For";
                        };

                        user_header = mkOption {
                          type = types.str;
                          default = "Remote-User";
                          description = ''
                            Header containing the stable authenticated user identity.
                          '';
                          example = "Remote-User";
                        };

                        email_header = mkOption {
                          type = types.nullOr types.str;
                          default = null;
                          description = "Optional header containing the authenticated user's email address.";
                          example = "Remote-Email";
                        };

                        name_header = mkOption {
                          type = types.nullOr types.str;
                          default = null;
                          description = "Optional header containing the authenticated user's display name.";
                          example = "Remote-Name";
                        };

                        picture_header = mkOption {
                          type = types.nullOr types.str;
                          default = null;
                          description = "Optional header containing the authenticated user's profile picture URL.";
                          example = "Remote-Picture";
                        };
                      };
                    }
                  );
                  default = null;
                  description = ''
                    Delegate Headplane authentication to a trusted reverse proxy. See the
                    upstream [Proxy Authentication docs](https://github.com/tale/headplane/blob/main/docs/features/proxy-auth.md).
                  '';
                };

              };
            };
            default = { };
            description = "Server configuration for Headplane web application.";
          };

          headscale = mkOption {
            type = types.submodule {
              options = {
                api_key_path = mkOption {
                  type = types.nullOr types.path;
                  default = null;
                  description = ''
                    Path to a file containing a Headscale API key.
                    This is required for OIDC authentication aswell for the Headplane agent.
                  '';
                  example = lib.literalExpression "config.sops.secrets.headplane_pre_authkey.path";
                };

                url = mkOption {
                  type = types.str;
                  default = "http://127.0.0.1:${toString config.services.headscale.port}";
                  defaultText = lib.literalExpression "http://127.0.0.1:\${toString config.services.headscale.port}";
                  description = ''
                    The URL to your Headscale instance.
                    All API requests are routed through this URL.
                    THIS IS NOT the gRPC endpoint, but the HTTP endpoint.
                    IMPORTANT: If you are using TLS this MUST be set to `https://`.
                  '';
                  example = "https://headscale.example.com";
                };

                tls_cert_path = mkOption {
                  type = types.nullOr types.path;
                  default = null;
                  description = ''
                    Path to a file containing the TLS certificate.
                  '';
                  example = lib.literalExpression "config.sops.secrets.tls_cert.path";
                };

                public_url = mkOption {
                  type = types.nullOr types.str;
                  default = config.services.headscale.settings.server_url;
                  defaultText = lib.literalExpression "config.services.headscale.settings.server_url";
                  description = "Public URL if different. This affects certain parts of the web UI.";
                  example = "https://headscale.example.com";
                };

                config_path = mkOption {
                  type = types.nullOr types.path;
                  default = "${config.services.headscale.configFile}";
                  defaultText = lib.literalExpression "config.services.headscale.configFile";
                  description = ''
                    Path to the Headscale configuration file.
                    This is optional, but HIGHLY recommended for the best experience.
                    If this is read only, Headplane will show your configuration settings
                    in the Web UI, but they cannot be changed.
                  '';
                  example = "/etc/headscale/config.yaml";
                };

                config_strict = mkEnableOption ''
                  Headplane internally validates the Headscale configuration
                  to ensure that it changes the configuration in a safe way.
                  Disabled by default because it clashes with how the Headplane works in NixOS.
                '';

                dns_records_path = mkOption {
                  type = types.nullOr types.path;
                  default = null;
                  description = ''
                    If you are using `dns.extra_records_path` in your Headscale configuration, you need to set this to the path for Headplane to be able to read the DNS records.
                    Ensure that the file is both readable and writable by the Headplane process.
                    When using this, Headplane will no longer need to automatically restart Headscale for DNS record changes.
                  '';
                  example = "/var/lib/headplane/extra_records.json";
                };
              };
            };
            default = { };
            description = "Headscale specific settings for Headplane integration.";
          };

          integration = mkOption {
            type = types.submodule {
              options = {
                agent = mkOption {
                  type = types.nullOr (
                    types.submodule {
                      options = {
                        enabled = mkOption {
                          type = types.bool;
                          default = false;
                          description = ''
                            The Headplane agent allows retrieving information about nodes.
                            This allows the UI to display version, OS, and connectivity data.
                            You will see the Headplane agent in your Tailnet as a node when it connects.
                          '';
                        };

                        executable_path = mkOption {
                          type = types.path;
                          readOnly = true;
                          default = "${cfg.agent.package}/bin/hp_agent";
                          defaultText = lib.literalExpression ''"''${config.services.headplane.agent.package}/bin/hp_agent"'';
                          description = ''
                            Path to the headplane agent binary.
                          '';
                        };

                        host_name = mkOption {
                          type = types.str;
                          default = "headplane-agent";
                          description = "Optionally change the name of the agent in the Tailnet.";
                        };

                        cache_ttl = mkOption {
                          type = types.ints.positive;
                          default = 180000;
                          description = ''
                            How long to cache agent information (in milliseconds).
                            If you want data to update faster, reduce the TTL, but this will increase the frequency of requests to Headscale.
                          '';
                        };

                        work_dir = mkOption {
                          type = types.path;
                          default = "/var/lib/headplane/agent";
                          description = ''
                            Do not change this unless you are running a custom deployment.
                            The work_dir represents where the agent will store its data to be able to automatically reauthenticate with your Tailnet.
                            It needs to be writable by the user running the Headplane process.
                          '';
                        };
                      };
                    }
                  );
                  default = null;
                  description = "Agent configuration for the Headplane agent.";
                };

                proc = mkOption {
                  type = types.submodule {
                    options = {
                      enabled = mkOption {
                        type = types.bool;
                        default = true;
                        description = ''
                          Enable "Native" integration that works when Headscale and
                          Headplane are running outside of a container. There is no additional
                          configuration, but you need to ensure that the Headplane process
                          can terminate the Headscale process.
                        '';
                      };
                    };
                  };
                  default = { };
                  description = "Native process integration settings.";
                };
              };
            };
            default = { };
            description = "Integration configurations for Headplane to interact with Headscale.";
          };

          oidc = mkOption {
            type = types.nullOr (
              types.submodule {
                options = {
                  enabled = mkOption {
                    type = types.bool;
                    default = true;
                    description = ''
                      Explicitly control OIDC availability.
                      Set to false to define OIDC config without enabling it.
                    '';
                  };

                  issuer = mkOption {
                    type = types.str;
                    description = "URL to OpenID issuer.";
                    example = "https://provider.example.com/issuer-url";
                  };

                  client_id = mkOption {
                    type = types.str;
                    description = "The client ID for the OIDC client.";
                    example = "your-client-id";
                  };

                  client_secret_path = mkOption {
                    type = types.nullOr types.path;
                    default = null;
                    description = ''
                      Path to a file containing the OIDC client secret.
                    '';
                    example = lib.literalExpression "config.sops.secrets.oidc_client_secret.path";
                  };

                  disable_api_key_login = mkOption {
                    type = types.bool;
                    default = false;
                    description = "Whether to disable API key login.";
                  };

                  token_endpoint_auth_method = mkOption {
                    type = types.nullOr (
                      types.enum [
                        "client_secret_post"
                        "client_secret_basic"
                        "client_secret_jwt"
                      ]
                    );
                    default = null;
                    description = ''
                      The token endpoint authentication method.
                      If not set, Headplane will auto-detect the best method
                      and fall back to client_secret_basic.
                    '';
                  };

                  use_pkce = mkOption {
                    type = types.bool;
                    default = false;
                    description = ''
                      Whether to use PKCE when authenticating users.
                      Your OIDC provider must support PKCE and it must be enabled on the client.
                    '';
                  };

                  profile_picture_source = mkOption {
                    type = types.enum [
                      "oidc"
                      "gravatar"
                    ];
                    default = "oidc";
                    description = "Source for user profile pictures.";
                  };

                  scope = mkOption {
                    type = types.str;
                    default = "openid email profile";
                    description = "OIDC scope to request.";
                  };

                  extra_params = mkOption {
                    type = types.nullOr (types.attrsOf types.str);
                    default = null;
                    description = "Extra parameters to send to the OIDC provider.";
                    example = {
                      prompt = "consent";
                    };
                  };

                  authorization_endpoint = mkOption {
                    type = types.nullOr types.str;
                    default = null;
                    description = "Custom authorization endpoint URL.";
                    example = "https://provider.example.com/authorize";
                  };

                  token_endpoint = mkOption {
                    type = types.nullOr types.str;
                    default = null;
                    description = "Custom token endpoint URL.";
                    example = "https://provider.example.com/token";
                  };

                  userinfo_endpoint = mkOption {
                    type = types.nullOr types.str;
                    default = null;
                    description = "Custom userinfo endpoint URL.";
                    example = "https://provider.example.com/userinfo";
                  };
                };
              }
            );
            default = null;
            description = "OIDC Configuration for authentication.";
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
          };
        };
      };
      default = { };
    };
  };

  config = mkIf cfg.enable {
    assertions = [
      {
        assertion = config.services.headscale.enable;
        message = ''
          services.headplane requires services.headscale.enable = true.
          The headplane module references the headscale systemd unit
          (in `after`/`requires`) and reads its configFile, port, user,
          and group. Enable headscale or disable headplane.
        '';
      }
      {
        assertion = cfg.settings.server.cookie_secret_path != null;
        message = ''
          services.headplane.settings.server.cookie_secret_path must be set.
          Headplane refuses to start without either `cookie_secret` or
          `cookie_secret_path` (validated at startup, see upstream
          app/server/config/schema.ts). The NixOS module only exposes the
          *_path form to keep secrets out of the world-readable /nix/store.
          Provide a path to a file containing a 32-character secret, e.g.
          via systemd `LoadCredential` or sops-nix.
        '';
      }
      {
<<<<<<< HEAD
<<<<<<< HEAD
        assertion = cfg.settings.oidc == null || cfg.settings.headscale.api_key_path != null;
=======
<<<<<<< HEAD
        assertion = cfg.settings.oidc == null || cfg.settings.headscale.api_key_path != null;
=======
        assertion = !cfg.settings.oidc.enabled || cfg.settings.headscale.api_key_path != null;
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
        assertion = !cfg.settings.oidc.enabled || cfg.settings.headscale.api_key_path != null;
=======
        assertion = cfg.settings.oidc == null || cfg.settings.headscale.api_key_path != null;
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
        message = ''
          services.headplane.settings.headscale.api_key_path must be set
          when services.headplane.settings.oidc is non-null.
          Headplane's OIDC flow requires a Headscale API key to mint sessions.
        '';
      }
      {
<<<<<<< HEAD
<<<<<<< HEAD
        assertion =
          agentSettings == null || !agentSettings.enabled || cfg.settings.headscale.api_key_path != null;
=======
<<<<<<< HEAD
        assertion =
          agentSettings == null || !agentSettings.enabled || cfg.settings.headscale.api_key_path != null;
=======
        assertion = !agentSettings.enabled || cfg.settings.headscale.api_key_path != null;
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
        assertion = !agentSettings.enabled || cfg.settings.headscale.api_key_path != null;
=======
        assertion =
          agentSettings == null || !agentSettings.enabled || cfg.settings.headscale.api_key_path != null;
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
        message = ''
          services.headplane.settings.headscale.api_key_path must be set when the agent is enabled.
        '';
      }
      {
<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
<<<<<<< HEAD
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
        assertion =
          cfg.settings.server.proxy_auth == null
          || !cfg.settings.server.proxy_auth.enabled
          || cfg.settings.headscale.api_key_path != null;
<<<<<<< HEAD
=======
=======
        assertion = !cfg.settings.server.proxy_auth.enabled || cfg.settings.headscale.api_key_path != null;
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
        assertion = !cfg.settings.server.proxy_auth.enabled || cfg.settings.headscale.api_key_path != null;
=======
        assertion =
          cfg.settings.server.proxy_auth == null
          || !cfg.settings.server.proxy_auth.enabled
          || cfg.settings.headscale.api_key_path != null;
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
        message = ''
          services.headplane.settings.headscale.api_key_path must be set
          when services.headplane.settings.server.proxy_auth.enabled is true.
          Proxy authentication requires a Headscale API key to make Headscale
          API calls on behalf of proxy-authenticated users.
        '';
      }
    ];

<<<<<<< HEAD
<<<<<<< HEAD
=======
<<<<<<< HEAD
<<<<<<< HEAD
=======
=======
=======
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    warnings =
      lib.optional
        (
          !cfg.settings.oidc.enabled
          && lib.any (p: p cfg.settings.oidc) [
            # `issuer` and `client_id` have no default and error when unset, so
            # guard the read; success means the user set them.
            (o: (builtins.tryEval o.issuer).success)
            (o: (builtins.tryEval o.client_id).success)
            # The remaining predefined leaves default to `null` and are always
            # readable; a non-null value means the user set them.
            (o: o.client_secret_path != null)
            (o: o.authorization_endpoint != null)
            (o: o.token_endpoint != null)
            (o: o.userinfo_endpoint != null)
          ]
        )
        ''
          services.headplane.settings.oidc.enable is now `false` by default. You have
          set OIDC-related options under services.headplane.settings.oidc, but OIDC
          will stay disabled until you explicitly set
          `services.headplane.settings.oidc.enable = true`.
        '';

<<<<<<< HEAD
>>>>>>> 157bc1a4c1 (fluxer-canary-bin: 2026.1205.230414 -> 2026.1213.22758 (#603328))
<<<<<<< HEAD
>>>>>>> e66ed1b40d (fosrl-pangolin: 1.27.1 -> 1.28.3)
=======
=======
=======
>>>>>>> f9646b2ab2 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 8e64950670 (fosrl-pangolin: 1.27.1 -> 1.28.3)
>>>>>>> 9349bdffaf (fosrl-pangolin: 1.27.1 -> 1.28.3)
    environment = {
      systemPackages = [ cfg.package ];
      etc."headplane/config.yaml".source = settingsFile;
    };

    systemd.services.headplane = {
      description = "Headscale Web UI";

      wantedBy = [ "multi-user.target" ];
      wants = [ "network-online.target" ];
      after = [
        "network-online.target"
        config.systemd.services.headscale.name
      ];
      requires = [ config.systemd.services.headscale.name ];
      restartTriggers = [ settingsFile ];

      environment = {
        HEADPLANE_DEBUG_LOG = toString cfg.debug;
      };
      serviceConfig = {
        User = config.services.headscale.user;
        Group = config.services.headscale.group;
        StateDirectory = "headplane";

        ExecStart = lib.getExe cfg.package;
        Restart = "always";
        RestartSec = 5;

        # TODO: Harden `systemd` security according to the "The Principle of Least Power".
        # See: `$ systemd-analyze security headplane`.
      };
    };
  };
}
