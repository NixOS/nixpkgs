{
  config,
  lib,
  pkgs,
  ...
}:

with lib;

let
  cfg = config.services.nginx;
  inherit (config.security.acme) certs;
  vhostsConfigs = attrValues virtualHosts;
  acmeEnabledVhosts = filter (
    vhostConfig: vhostConfig.enableACME || vhostConfig.useACMEHost != null
  ) vhostsConfigs;
  vhostCertNames = unique (map (hostOpts: hostOpts.certName) acmeEnabledVhosts);
  virtualHosts = mapAttrs (
    vhostName: vhostConfig:
    let
      serverName = if vhostConfig.serverName != null then vhostConfig.serverName else vhostName;
      certName = if vhostConfig.useACMEHost != null then vhostConfig.useACMEHost else serverName;
    in
    vhostConfig
    // {
      inherit serverName certName;
    }
    // (optionalAttrs (vhostConfig.enableACME || vhostConfig.useACMEHost != null) {
      sslCertificate = "${certs.${certName}.directory}/fullchain.pem";
      sslCertificateKey = "${certs.${certName}.directory}/key.pem";
      sslTrustedCertificate =
        if vhostConfig.sslTrustedCertificate != null then
          vhostConfig.sslTrustedCertificate
        else
          "${certs.${certName}.directory}/chain.pem";
    })
  ) cfg.virtualHosts;
  inherit (config.networking) enableIPv6;

  # Mime.types values are taken from brotli sample configuration - https://github.com/google/ngx_brotli
  # and Nginx Server Configs - https://github.com/h5bp/server-configs-nginx
  # "text/html" is implicitly included in {brotli,gzip,zstd}_types
  compressMimeTypes = [
    "application/atom+xml"
    "application/geo+json"
    "application/javascript" # Deprecated by IETF RFC 9239, but still widely used
    "application/json"
    "application/ld+json"
    "application/manifest+json"
    "application/rdf+xml"
    "application/rss+xml" # What the default (mailcap) mime.types maps ".rss" to
    "application/vnd.api+json"
    "application/vnd.ms-fontobject"
    "application/wasm"
    "application/x-javascript" # Legacy alias of "application/javascript", still emitted by some upstreams
    "application/x-rss+xml"
    "application/x-web-app-manifest+json"
    "application/xhtml+xml"
    "application/xliff+xml"
    "application/xml"
    "font/collection"
    "font/otf"
    "font/ttf"
    "image/bmp"
    "image/svg+xml"
    "image/vnd.microsoft.icon"
    "image/x-icon" # What nginx's own mime.types maps ".ico" to, see services.nginx.defaultMimeTypes
    "image/x-ms-bmp" # What nginx's own mime.types maps ".bmp" to, see services.nginx.defaultMimeTypes
    "text/cache-manifest"
    "text/calendar"
    "text/css"
    "text/csv"
    "text/javascript"
    "text/markdown"
    "text/plain"
    "text/vcard"
    "text/vnd.rim.location.xloc"
    "text/vtt"
    "text/x-component"
    "text/x-cross-domain-policy"
    "text/xml"
  ];

  defaultFastcgiParams = {
    SCRIPT_FILENAME = "$document_root$fastcgi_script_name";
    QUERY_STRING = "$query_string";
    REQUEST_METHOD = "$request_method";
    CONTENT_TYPE = "$content_type";
    CONTENT_LENGTH = "$content_length";

    SCRIPT_NAME = "$fastcgi_script_name";
    REQUEST_URI = "$request_uri";
    DOCUMENT_URI = "$document_uri";
    DOCUMENT_ROOT = "$document_root";
    SERVER_PROTOCOL = "$server_protocol";
    REQUEST_SCHEME = "$scheme";
    HTTPS = "$https if_not_empty";

    GATEWAY_INTERFACE = "CGI/1.1";
    SERVER_SOFTWARE = "nginx/$nginx_version";

    REMOTE_ADDR = "$remote_addr";
    REMOTE_PORT = "$remote_port";
    SERVER_ADDR = "$server_addr";
    SERVER_PORT = "$server_port";
    SERVER_NAME = "$server_name";

    REDIRECT_STATUS = "200";
  };

  recommendedProxyConfig = pkgs.writeText "nginx-recommended-proxy_set_header-headers.conf" ''
    proxy_set_header        Host $host;
    proxy_set_header        X-Real-IP $remote_addr;
    proxy_set_header        X-Forwarded-For $proxy_add_x_forwarded_for;
    proxy_set_header        X-Forwarded-Proto $scheme;
    proxy_set_header        X-Forwarded-Host $host;
    proxy_set_header        X-Forwarded-Server $hostname;
  '';

  proxyCachePathConfig = concatStringsSep "\n" (
    mapAttrsToList (name: proxyCachePath: ''
      proxy_cache_path ${
        concatStringsSep " " [
          "/var/cache/nginx/${name}"
          "keys_zone=${proxyCachePath.keysZoneName}:${proxyCachePath.keysZoneSize}"
          "levels=${proxyCachePath.levels}"
          "use_temp_path=${if proxyCachePath.useTempPath then "on" else "off"}"
          "inactive=${proxyCachePath.inactive}"
          "max_size=${proxyCachePath.maxSize}"
        ]
      };
    '') (filterAttrs (name: conf: conf.enable) cfg.proxyCachePath)
  );

  # openresty bundles the lua module and resty.core; stock nginx needs them added.
  packageBundlesLua = p: lib.getName p == "openresty";
  luaEnv = pkgs.luajit_openresty.withPackages (
    ps:
    lib.optional (cfg.lua.enable && !packageBundlesLua cfg.package) ps.lua-resty-core
    ++ cfg.lua.extraPackages ps
  );
  luaVersion = pkgs.luajit_openresty.luaversion;
  # Lua modules install under lib/lua or share/lua depending on the package; ;; keeps nginx's defaults.
  luaConfig = ''
    lua_package_path '${
      lib.concatMapStringsSep ";" (s: "${luaEnv}/${s}") [
        "lib/lua/${luaVersion}/?.lua"
        "lib/lua/${luaVersion}/?/init.lua"
        "share/lua/${luaVersion}/?.lua"
        "share/lua/${luaVersion}/?/init.lua"
      ]
    };;';
    lua_package_cpath '${luaEnv}/lib/lua/${luaVersion}/?.so;;';
    lua_ssl_trusted_certificate ${config.security.pki.caBundle};
  '';

  toUpstreamParameter =
    key: value:
    if builtins.isBool value then lib.optionalString value key else "${key}=${toString value}";

  upstreamConfig = toString (
    flip mapAttrsToList cfg.upstreams (
      name: upstream: ''
        upstream ${name} {
          ${toString (
            flip mapAttrsToList upstream.servers (
              name: server: ''
                server ${name} ${
                  concatStringsSep " " (mapAttrsToList toUpstreamParameter (filterAttrs (_: v: v != null) server))
                };
              ''
            )
          )}
          ${upstream.extraConfig}
        }
      ''
    )
  );

  commonHttpConfig = ''
    # Load mime types and configure maximum size of the types hash tables.
    include ${cfg.defaultMimeTypes};
    types_hash_max_size ${toString cfg.typesHashMaxSize};

    include ${cfg.package}/conf/fastcgi.conf;
    include ${cfg.package}/conf/uwsgi_params;

    default_type application/octet-stream;
  '';

  configFile =
    (
      if cfg.checkConfig.enable then
        (pkgs.writers.writeNginxConfig (
          {
            skips = lib.concatStringsSep "," cfg.checkConfig.skips;
          }
          // cfg.checkConfig.extraArgs
        ))
      else
        pkgs.writeText
    )
      "nginx.conf"
      ''
        ${cfg.prependConfig}

        pid /run/nginx/nginx.pid;
        error_log ${cfg.logError};
        daemon off;

        worker_processes ${toString cfg.workerProcesses};

        # load_module is a main-context directive that must precede events{}/http{}.
        ${optionalString (
          (cfg.package.dynamicModules or [ ]) != [ ]
        ) "include ${cfg.package}/etc/nginx/dynamic-modules.conf;"}

        ${optionalString cfg.enableQuicBPF ''
          quic_bpf on;
        ''}

        ${cfg.config}

        ${optionalString (cfg.eventsConfig != "" || cfg.config == "") ''
          events {
            ${cfg.eventsConfig}
          }
        ''}

        ${optionalString (cfg.httpConfig == "" && cfg.config == "") ''
          http {
            ${commonHttpConfig}

            ${optionalString (cfg.resolver.addresses != [ ]) ''
              resolver ${toString cfg.resolver.addresses} ${
                optionalString (cfg.resolver.valid != "") "valid=${cfg.resolver.valid}"
              } ${optionalString (!cfg.resolver.ipv4) "ipv4=off"} ${
                optionalString (!cfg.resolver.ipv6) "ipv6=off"
              };
            ''}
            ${upstreamConfig}

            ${optionalString cfg.recommendedOptimisation ''
              # optimisation
              sendfile on;
              tcp_nopush on;
              tcp_nodelay on;
              keepalive_timeout 65;
            ''}

            ssl_protocols ${cfg.sslProtocols};
            ${optionalString (cfg.sslCiphers != null)
              "ssl_ciphers ${
                if lib.isList cfg.sslCiphers then (lib.concatStringsSep ":" cfg.sslCiphers) else cfg.sslCiphers
              };"
            }

            ${optionalString cfg.recommendedTlsSettings ''
              # Consider https://configurator.tlsref.org/#server=nginx&config=intermediate as the lower bound

              ssl_conf_command Groups "X25519MLKEM768:SecP256r1MLKEM768:SecP384r1MLKEM1024 / P-384:P-521 / X25519:P-256";

              # While we allow EC256 key exchanges, prefer server cipher order and deprioritize them.
              ssl_prefer_server_ciphers on;

              # Support TLS session resumption (cache and tickets)
              ssl_session_cache shared:SSL:10m; # ~40k sessions
              ssl_session_timeout 1d;
            ''}

            ${optionalString (cfg.echConfigurations != [ ]) (
              concatMapStringsSep "\n" (configuration: ''
                ssl_ech_file ${configuration.configFile};
              '') cfg.echConfigurations
            )}

            ${optionalString cfg.recommendedBrotliSettings ''
              brotli on;
              brotli_static on;
              brotli_comp_level 5;
              brotli_window 512k;
              brotli_min_length 256;
              brotli_types ${lib.concatStringsSep " " compressMimeTypes};
            ''}

            ${optionalString cfg.recommendedGzipSettings
              # https://docs.nginx.com/nginx/admin-guide/web-server/compression/
              ''
                gzip on;
                gzip_static on;
                gzip_vary on;
                gzip_comp_level 5;
                gzip_min_length 256;
                gzip_proxied expired no-cache no-store private auth;
                gzip_types ${lib.concatStringsSep " " compressMimeTypes};
              ''
            }

            ${optionalString cfg.experimentalZstdSettings ''
              zstd on;
              zstd_comp_level 9;
              zstd_min_length 256;
              zstd_static on;
              zstd_types ${lib.concatStringsSep " " compressMimeTypes};
            ''}

            ${optionalString cfg.recommendedProxySettings ''
              proxy_redirect          off;
              proxy_connect_timeout   ${cfg.proxyTimeout};
              proxy_send_timeout      ${cfg.proxyTimeout};
              proxy_read_timeout      ${cfg.proxyTimeout};
              include ${recommendedProxyConfig};
            ''}

            ${optionalString cfg.recommendedUwsgiSettings ''
              uwsgi_connect_timeout   ${cfg.uwsgiTimeout};
              uwsgi_send_timeout      ${cfg.uwsgiTimeout};
              uwsgi_read_timeout      ${cfg.uwsgiTimeout};
              uwsgi_param             HTTP_CONNECTION "";
              include ${cfg.package}/conf/uwsgi_params;
            ''}

            ${optionalString (cfg.mapHashBucketSize != null) ''
              map_hash_bucket_size ${toString cfg.mapHashBucketSize};
            ''}

            ${optionalString (cfg.mapHashMaxSize != null) ''
              map_hash_max_size ${toString cfg.mapHashMaxSize};
            ''}

            ${optionalString (cfg.serverNamesHashBucketSize != null) ''
              server_names_hash_bucket_size ${toString cfg.serverNamesHashBucketSize};
            ''}

            ${optionalString (cfg.serverNamesHashMaxSize != null) ''
              server_names_hash_max_size ${toString cfg.serverNamesHashMaxSize};
            ''}

            # $connection_upgrade is used for websocket proxying
            map $http_upgrade $connection_upgrade {
                default upgrade;
                '''      close;
            }
            client_max_body_size ${cfg.clientMaxBodySize};

            server_tokens ${if cfg.serverTokens then "on" else "off"};

            ${optionalString cfg.lua.enable luaConfig}

            ${cfg.commonHttpConfig}

            ${proxyCachePathConfig}

            ${vhosts}

            ${cfg.appendHttpConfig}
          }''}

        ${optionalString (cfg.httpConfig != "") ''
          http {
            ${commonHttpConfig}
            ${cfg.httpConfig}
          }''}

        ${optionalString (cfg.streamConfig != "") ''
          stream {
            ${cfg.streamConfig}
          }
        ''}

        ${cfg.appendConfig}
      '';

  configPath = if cfg.enableReload then "/etc/nginx/nginx.conf" else configFile;

  execCommand = "${cfg.package}/bin/nginx -c '${configPath}'";

  vhosts = concatStringsSep "\n" (
    mapAttrsToList (
      vhostName: vhost:
      let
        onlySSL = vhost.onlySSL;
        hasSSL = onlySSL || vhost.addSSL || vhost.forceSSL;

        # First evaluation of defaultListen based on a set of listen lines.
        mkDefaultListenVhost =
          listenLines:
          # If this vhost has SSL or is a SSL rejection host.
          # We enable a TLS variant for lines without explicit ssl or ssl = true.
          optionals (hasSSL || vhost.rejectSSL) (
            map (
              listen:
              {
                port = if (hasPrefix "unix:" listen.addr) then null else cfg.defaultSSLListenPort;
                ssl = true;
              }
              // listen
            ) (filter (listen: !(listen ? ssl) || listen.ssl) listenLines)
          )
          # If this vhost is supposed to serve HTTP
          # We provide listen lines for those without explicit ssl or ssl = false.
          ++ optionals (!onlySSL) (
            map (
              listen:
              {
                port = if (hasPrefix "unix:" listen.addr) then null else cfg.defaultHTTPListenPort;
                ssl = false;
              }
              // listen
            ) (filter (listen: !(listen ? ssl) || !listen.ssl) listenLines)
          );

        defaultListen =
          if vhost.listen != [ ] then
            vhost.listen
          else if cfg.defaultListen != [ ] then
            mkDefaultListenVhost
              # Cleanup nulls which will mess up with //.
              # TODO: is there a better way to achieve this? i.e. mergeButIgnoreNullPlease?
              (map (listenLine: filterAttrs (_: v: (v != null)) listenLine) cfg.defaultListen)
          else
            let
              addrs = if vhost.listenAddresses != [ ] then vhost.listenAddresses else cfg.defaultListenAddresses;
            in
            mkDefaultListenVhost (map (addr: { inherit addr; }) addrs);

        hostListen = if vhost.forceSSL then filter (x: x.ssl) defaultListen else defaultListen;

        # If there's any location setting `useGrpcErrorPages`, we need to add the location blocks.
        locationsWantGrpcErrorPages = builtins.any (location: location.useGrpcErrorPages) (
          attrValues vhost.locations
        );

        listenString =
          {
            addr,
            port,
            ssl,
            proxyProtocol ? false,
            extraParameters ? [ ],
            ...
          }:
          # UDP listener for QUIC transport protocol.
          (optionalString (ssl && vhost.quic) (
            "
            listen ${addr}${optionalString (port != null) ":${toString port}"} quic "
            + optionalString vhost.default "default_server "
            + optionalString (vhost.reuseport && !(lib.hasPrefix "unix:" addr)) "reuseport "
            + optionalString (extraParameters != [ ]) (
              concatStringsSep " " (
                let
                  inCompatibleParameters = [
                    "accept_filter"
                    "backlog"
                    "deferred"
                    "fastopen"
                    "http2"
                    "proxy_protocol"
                    "so_keepalive"
                    "ssl"
                  ];
                  isCompatibleParameter = param: !(any (p: lib.hasPrefix p param) inCompatibleParameters);
                in
                filter isCompatibleParameter extraParameters
              )
            )
            + ";"
          ))
          + "
            listen ${addr}${optionalString (port != null) ":${toString port}"} "
          + optionalString (ssl && vhost.http2 && oldHTTP2) "http2 "
          + optionalString ssl "ssl "
          + optionalString vhost.default "default_server "
          + optionalString (vhost.reuseport && !(lib.hasPrefix "unix:" addr)) "reuseport "
          + optionalString proxyProtocol "proxy_protocol "
          + optionalString (extraParameters != [ ]) (concatStringsSep " " extraParameters)
          + ";";

        redirectListen = filter (x: !x.ssl) defaultListen;

        # The acme-challenge location doesn't need to be added if we are not using any automated
        # certificate provisioning and can also be omitted when we use a certificate obtained via a DNS-01 challenge
        acmeName = if vhost.useACMEHost != null then vhost.useACMEHost else vhost.serverName;
        acmeLocation =
          optionalString
            (
              (vhost.enableACME || vhost.useACMEHost != null)
              && config.security.acme.certs.${acmeName}.dnsProvider == null
            )
            # Rule for legitimate ACME Challenge requests (like /.well-known/acme-challenge/xxxxxxxxx)
            # We use ^~ here, so that we don't check any regexes (which could
            # otherwise easily override this intended match accidentally).
            ''
              location ^~ /.well-known/acme-challenge/ {
                ${optionalString (vhost.acmeFallbackHost != null) "try_files $uri @acme-fallback;"}
                ${optionalString (vhost.acmeRoot != null) "root ${vhost.acmeRoot};"}
                auth_basic off;
                auth_request off;
              }
              ${optionalString (vhost.acmeFallbackHost != null) ''
                location @acme-fallback {
                  auth_basic off;
                  auth_request off;
                  proxy_pass http://${vhost.acmeFallbackHost};
                  proxy_set_header Host $host;
                }
              ''}
            '';

      in
      ''
        ${optionalString vhost.forceSSL ''
          server {
            ${concatMapStringsSep "\n" listenString redirectListen}

            server_name ${vhost.serverName} ${concatStringsSep " " vhost.serverAliases};

            location / {
              return ${toString vhost.redirectCode} https://$host$request_uri;
            }
            ${acmeLocation}
          }
        ''}

        server {
          ${concatMapStringsSep "\n" listenString hostListen}
          server_name ${vhost.serverName} ${concatStringsSep " " vhost.serverAliases};
          ${optionalString (hasSSL && vhost.http2 && !oldHTTP2) ''
            http2 on;
          ''}
          ${optionalString (hasSSL && vhost.quic) ''
            http3 ${if vhost.http3 then "on" else "off"};
            http3_hq ${if vhost.http3_hq then "on" else "off"};
          ''}
          ${optionalString hasSSL ''
            ssl_certificate ${vhost.sslCertificate};
            ssl_certificate_key ${vhost.sslCertificateKey};
          ''}
          ${optionalString (hasSSL && vhost.sslTrustedCertificate != null) ''
            ssl_trusted_certificate ${vhost.sslTrustedCertificate};
          ''}
          ${optionalString vhost.rejectSSL ''
            ssl_reject_handshake on;
          ''}
          ${optionalString (hasSSL && vhost.kTLS) ''
            ssl_conf_command Options KTLS;
          ''}

          ${mkBasicAuth vhostName vhost}

          ${optionalString locationsWantGrpcErrorPages ''
            include ${./grpc-locations.conf};
          ''}

          ${optionalString (vhost.root != null) "root ${vhost.root};"}

          ${optionalString (vhost.globalRedirect != null) ''
            location / {
              return ${toString vhost.redirectCode} http${optionalString hasSSL "s"}://${vhost.globalRedirect}$request_uri;
            }
          ''}
          ${acmeLocation}
          ${mkLocations vhost.locations}

          ${vhost.extraConfig}
        }
      ''
    ) virtualHosts
  );
  mkLocations =
    locations:
    concatStringsSep "\n" (
      map (config: ''
        location ${config.location} {
          ${optionalString (
            config.proxyPass != null && !cfg.proxyResolveWhileRunning
          ) "proxy_pass ${config.proxyPass};"}
          ${optionalString (config.proxyPass != null && cfg.proxyResolveWhileRunning) ''
            set $nix_proxy_target "${config.proxyPass}";
            proxy_pass $nix_proxy_target;
          ''}
          ${optionalString (config.proxyPass != null && config.proxyWebsockets) ''
            proxy_http_version 1.1;
            proxy_set_header Upgrade $http_upgrade;
            proxy_set_header Connection $connection_upgrade;
          ''}
          ${optionalString (
            config.uwsgiPass != null && !cfg.uwsgiResolveWhileRunning
          ) "uwsgi_pass ${config.uwsgiPass};"}
          ${optionalString (config.uwsgiPass != null && cfg.uwsgiResolveWhileRunning) ''
            set $nix_proxy_target "${config.uwsgiPass}";
            uwsgi_pass $nix_proxy_target;
          ''}
          ${concatStringsSep "\n" (
            mapAttrsToList (n: v: ''fastcgi_param ${n} "${v}";'') (
              optionalAttrs (config.fastcgiParams != { }) (defaultFastcgiParams // config.fastcgiParams)
            )
          )}
          ${optionalString config.useGrpcErrorPages ''
            include ${./grpc-error-pages.conf};
          ''}
          ${optionalString (config.index != null) "index ${config.index};"}
          ${optionalString (config.tryFiles != null) "try_files ${config.tryFiles};"}
          ${optionalString (config.root != null) "root ${config.root};"}
          ${optionalString (config.alias != null) "alias ${config.alias};"}
          ${optionalString (config.return != null) "return ${toString config.return};"}
          ${config.extraConfig}
          ${optionalString (
            config.proxyPass != null && config.recommendedProxySettings
          ) "include ${recommendedProxyConfig};"}
          ${optionalString (
            config.uwsgiPass != null && config.recommendedUwsgiSettings
          ) "include ${cfg.package}/conf/uwsgi_params;"}
          ${mkBasicAuth "sublocation" config}
        }
      '') (sortProperties (mapAttrsToList (k: v: v // { location = k; }) locations))
    );

  mkBasicAuth =
    name: zone:
    optionalString (zone.basicAuthFile != null || zone.basicAuth != { }) (
      let
        auth_file =
          if zone.basicAuthFile != null then zone.basicAuthFile else mkHtpasswd name zone.basicAuth;
      in
      ''
        auth_basic secured;
        auth_basic_user_file ${auth_file};
      ''
    );
  mkHtpasswd =
    name: authDef:
    pkgs.writeText "${name}.htpasswd" (
      concatStringsSep "\n" (
        mapAttrsToList (user: password: ''
          ${user}:{PLAIN}${password}
        '') authDef
      )
    );

  mkCertOwnershipAssertion = import ../../../security/acme/mk-cert-ownership-assertion.nix lib;

  oldHTTP2 = (versionOlder cfg.package.version "1.25.1" && !(cfg.package.pname == "angie"));
in

{
  options = {
    services.nginx = {
      enable = mkEnableOption "Nginx Web Server";

      statusPage = mkOption {
        default = false;
        type = types.bool;
        description = ''
          Enable status page reachable from localhost on http://127.0.0.1/nginx_status.
        '';
      };

      recommendedTlsSettings = mkOption {
        default = false;
        type = types.bool;
        description = ''
          Enable recommended TLS settings.
        '';
      };

      echConfigurations = mkOption {
        default = [ ];
        type = types.listOf (
          types.submodule {
            options = {
              configFile = mkOption {
                type = types.pathWith { inStore = false; };
                example = "/var/lib/nginx/ech-2026.pem";
                description = ''
                  Path to the file containing both private key and ECHConfig in PEM
                  format.

                  This file will be generated if it does not exist and
                  {option}`publicName` is set.

                  ::: {.info}
                  The `ECHConfig` value must be published into a HTTPS resource
                  record ([RFC 9460]) so clients can retrieve it before setting up
                  the TLS socket.
                  :::

                  [RFC 9460](https://www.rfc-editor.org/info/rfc9460/)
                '';
              };

              publicName = mkOption {
                type = types.nullOr types.str;
                default = null;
                example = "ech.example.com";
                description = ''
                  Public name advertised in the ECHConfig.

                  This name is visible in the outer ClientHello. This is not
                  necessarily the hostname of the requested website.

                  This setting is only required during ECH config generation.
                '';
              };
            };
          }
        );
        description = ''
          List of ECH configurations, in order of preference.

          The first configuration is advertised to clients in ECH retry
          configurations. All configurations are used to decrypt incoming
          connections, allowing previous keys to remain valid during key
          rotation.
        '';
      };

      recommendedOptimisation = mkOption {
        default = false;
        type = types.bool;
        description = ''
          Enable recommended optimisation settings.
        '';
      };

      recommendedBrotliSettings = mkOption {
        default = false;
        type = types.bool;
        description = ''
          Enable recommended brotli settings.
          Learn more about compression in Brotli format [here](https://github.com/google/ngx_brotli/).

          This adds `pkgs.nginxModules.brotli` to `services.nginx.additionalModules`.
        '';
      };

      recommendedGzipSettings = mkOption {
        default = false;
        type = types.bool;
        description = ''
          Enable recommended gzip settings.
          Learn more about compression in Gzip format [here](https://docs.nginx.com/nginx/admin-guide/web-server/compression/).
        '';
      };

      experimentalZstdSettings = mkOption {
        default = false;
        type = types.bool;
        description = ''
          Enable alpha quality zstd module with recommended settings.
          Learn more about compression in Zstd format [here](https://github.com/tokers/zstd-nginx-module).

          This adds `pkgs.nginxModules.zstd` to `services.nginx.additionalModules`.
        '';
      };

      recommendedProxySettings = mkOption {
        default = false;
        type = types.bool;
        description = ''
          Whether to enable recommended proxy settings if a vhost does not specify the option manually.
        '';
      };

      proxyTimeout = mkOption {
        type = types.str;
        default = "60s";
        example = "20s";
        description = ''
          Change the proxy related timeouts in recommendedProxySettings.
        '';
      };

      recommendedUwsgiSettings = mkOption {
        default = false;
        type = types.bool;
        description = ''
          Whether to enable recommended uwsgi settings if a vhost does not specify the option manually.
        '';
      };

      uwsgiTimeout = mkOption {
        type = types.str;
        default = "60s";
        example = "20s";
        description = ''
          Change the uwsgi related timeouts in recommendedUwsgiSettings.
        '';
      };

      workerProcesses = mkOption {
        type = types.either types.ints.positive (types.enum [ "auto" ]);
        default = "auto";
        description = ''
          Defines the number of worker processes.
        '';
      };

      defaultListen = mkOption {
        type =
          with types;
          listOf (submodule {
            options = {
              addr = mkOption {
                type = str;
                description = "IP address.";
              };
              port = mkOption {
                type = nullOr port;
                description = "Port number.";
                default = null;
              };
              ssl = mkOption {
                type = nullOr bool;
                default = null;
                description = "Enable SSL.";
              };
              proxyProtocol = mkOption {
                type = bool;
                description = "Enable PROXY protocol.";
                default = false;
              };
              extraParameters = mkOption {
                type = listOf str;
                description = "Extra parameters of this listen directive.";
                default = [ ];
                example = [
                  "backlog=1024"
                  "deferred"
                ];
              };
            };
          });
        default = [ ];
        example = literalExpression ''
          [
            { addr = "10.0.0.12"; proxyProtocol = true; ssl = true; }
            { addr = "0.0.0.0"; }
            { addr = "[::0]"; }
          ]
        '';
        description = ''
          If vhosts do not specify listen, use these addresses by default.
          This option takes precedence over {option}`defaultListenAddresses` and
          other listen-related defaults options.
        '';
      };

      defaultListenAddresses = mkOption {
        type = types.listOf types.str;
        default = [ "0.0.0.0" ] ++ optional enableIPv6 "[::0]";
        defaultText = literalExpression ''[ "0.0.0.0" ] ++ lib.optional config.networking.enableIPv6 "[::0]"'';
        example = literalExpression ''[ "10.0.0.12" "[2002:a00:1::]" ]'';
        description = ''
          If vhosts do not specify listenAddresses, use these addresses by default.
          This is akin to writing `defaultListen = [ { addr = "0.0.0.0" } ]`.
        '';
      };

      defaultHTTPListenPort = mkOption {
        type = types.port;
        default = 80;
        example = 8080;
        description = ''
          If vhosts do not specify listen.port, use these ports for HTTP by default.
        '';
      };

      defaultSSLListenPort = mkOption {
        type = types.port;
        default = 443;
        example = 8443;
        description = ''
          If vhosts do not specify listen.port, use these ports for SSL by default.
        '';
      };

      defaultMimeTypes = mkOption {
        type = types.path;
        default = "${pkgs.mailcap}/etc/nginx/mime.types";
        defaultText = literalExpression "$''{pkgs.mailcap}/etc/nginx/mime.types";
        example = literalExpression "$''{pkgs.nginx}/conf/mime.types";
        description = ''
          Default MIME types for NGINX, as MIME types definitions from NGINX are very incomplete,
          we use by default the ones bundled in the mailcap package, used by most of the other
          Linux distributions.
        '';
      };

      package = mkOption {
        default = pkgs.nginxStable;
        defaultText = literalExpression "pkgs.nginxStable";
        type = types.package;
        apply =
          p:
          p.override {
            modules = lib.unique (
              p.modules
              ++ cfg.additionalModules
              ++ lib.optional (cfg.lua.enable && !packageBundlesLua p) pkgs.nginxModules.lua
            );
          };
        description = ''
          Nginx package to use. This defaults to the stable version. Note
          that the nginx team recommends to use the mainline version which
          available in nixpkgs as `nginxMainline`.
          Supported Nginx forks include `angie` and `openresty`.
        '';
      };

      additionalModules = mkOption {
        default = [ ];
        type = types.listOf (types.attrsOf types.anything);
        example = literalExpression "[ pkgs.nginxModules.echo ]";
        description = ''
          Additional [third-party nginx modules](https://www.nginx.com/resources/wiki/modules/)
          to install. Packaged modules are available in `pkgs.nginxModules`.
        '';
      };

      lua = {
        enable = mkEnableOption ''
          Lua scripting in nginx via OpenResty's lua-nginx-module,
          wiring up `lua_package_path`/`lua_package_cpath` for
          {option}`services.nginx.lua.extraPackages`.

          Use this to add Lua to a stock nginx. For the full OpenResty platform —
          required by libraries that depend on its bundled lualib (for example
          `lua-resty-openidc`, which needs `resty.string` and friends) — set
          {option}`services.nginx.package` to `pkgs.openresty` instead; this option
          then only sets up the search path and leaves OpenResty's built-in Lua
          module in place
        '';

        extraPackages = mkOption {
          type = types.functionTo (types.listOf types.package);
          default = ps: [ ];
          defaultText = literalExpression "ps: [ ]";
          example = literalExpression ''
            ps: with ps; [ lua-resty-openidc ]
          '';
          description = ''
            Extra Lua packages to put on `lua_package_path` / `lua_package_cpath`,
            for both stock nginx and `pkgs.openresty`. Packages are selected from
            `pkgs.luajit_openresty.pkgs`. `lua-resty-core`, which the Lua module
            requires to start, is added automatically.
          '';
        };
      };

      logError = mkOption {
        default = "stderr";
        type = types.str;
        description = ''
          Configures logging.
          The first parameter defines a file that will store the log. The
          special value stderr selects the standard error file. Logging to
          syslog can be configured by specifying the “syslog:” prefix.
          The second parameter determines the level of logging, and can be
          one of the following: debug, info, notice, warn, error, crit,
          alert, or emerg. Log levels above are listed in the order of
          increasing severity. Setting a certain log level will cause all
          messages of the specified and more severe log levels to be logged.
          If this parameter is omitted then error is used.
        '';
      };

      preStart = mkOption {
        type = types.lines;
        default = "";
        description = ''
          Shell commands executed before the service's nginx is started.
        '';
      };

      config = mkOption {
        type = types.str;
        default = "";
        description = ''
          Verbatim {file}`nginx.conf` configuration.
          This is mutually exclusive to any other config option for
          {file}`nginx.conf` except for
          - [](#opt-services.nginx.appendConfig)
          - [](#opt-services.nginx.httpConfig)
          - [](#opt-services.nginx.logError)

          If additional verbatim config in addition to other options is needed,
          [](#opt-services.nginx.appendConfig) should be used instead.
        '';
      };

      prependConfig = mkOption {
        type = types.lines;
        default = "";
        description = ''
          Configuration lines prepended to the generated Nginx
          configuration file. Can for example be used to load modules.
          {option}`prependConfig` can be specified more than once
          and its value will be concatenated (contrary to {option}`config`
          which can be set only once).
        '';
      };

      appendConfig = mkOption {
        type = types.lines;
        default = "";
        description = ''
          Configuration lines appended to the generated Nginx
          configuration file. Commonly used by different modules
          providing http snippets. {option}`appendConfig`
          can be specified more than once and its value will be
          concatenated (contrary to {option}`config` which
          can be set only once).
        '';
      };

      commonHttpConfig = mkOption {
        type = types.lines;
        default = "";
        example = ''
          resolver 127.0.0.1 valid=5s;

          log_format myformat '$remote_addr - $remote_user [$time_local] '
                              '"$request" $status $body_bytes_sent '
                              '"$http_referer" "$http_user_agent"';
        '';
        description = ''
          With nginx you must provide common http context definitions before
          they are used, e.g. log_format, resolver, etc. inside of server
          or location contexts. Use this attribute to set these definitions
          at the appropriate location.
        '';
      };

      httpConfig = mkOption {
        type = types.lines;
        default = "";
        description = ''
          Configuration lines to be set inside the http block.
          This is mutually exclusive with the structured configuration
          via virtualHosts and the recommendedXyzSettings configuration
          options. See appendHttpConfig for appending to the generated http block.
        '';
      };

      streamConfig = mkOption {
        type = types.lines;
        default = "";
        example = ''
          server {
            listen 127.0.0.1:53 udp reuseport;
            proxy_timeout 20s;
            proxy_pass 192.168.0.1:53535;
          }
        '';
        description = ''
          Configuration lines to be set inside the stream block.
        '';
      };

      eventsConfig = mkOption {
        type = types.lines;
        default = "";
        description = ''
          Configuration lines to be set inside the events block.
        '';
      };

      appendHttpConfig = mkOption {
        type = types.lines;
        default = "";
        description = ''
          Configuration lines to be appended to the generated http block.
          This is mutually exclusive with using config and httpConfig for
          specifying the whole http block verbatim.
        '';
      };

      enableReload = mkOption {
        default = false;
        type = types.bool;
        description = ''
          Reload nginx when configuration file changes (instead of restart).
          The configuration file is exposed at {file}`/etc/nginx/nginx.conf`.
          See also `systemd.services.*.restartIfChanged`.
        '';
      };

      enableQuicBPF = mkOption {
        default = false;
        type = types.bool;
        description = ''
          Enables routing of QUIC packets using eBPF. When enabled, this allows
          to support QUIC connection migration. The directive is only supported
          on Linux 5.7+.
          Note that enabling this option will make nginx run with extended
          capabilities that are usually limited to processes running as root
          namely `CAP_SYS_ADMIN` and `CAP_NET_ADMIN`.
        '';
      };

      user = mkOption {
        type = types.str;
        default = "nginx";
        description = "User account under which nginx runs.";
      };

      group = mkOption {
        type = types.str;
        default = "nginx";
        description = "Group account under which nginx runs.";
      };

      serverTokens = mkOption {
        type = types.bool;
        default = false;
        description = "Show nginx version in headers and error pages.";
      };

      clientMaxBodySize = mkOption {
        type = types.str;
        default = "10m";
        description = "Set nginx global client_max_body_size.";
      };

      sslCiphers = mkOption {
        type = types.nullOr (types.either types.str (types.listOf types.str));
        # Keep in sync with https://configurator.tlsref.org/#server=nginx&config=intermediate
        default = [
          "ECDHE-ECDSA-AES128-GCM-SHA256"
          "ECDHE-RSA-AES128-GCM-SHA256"
          "ECDHE-ECDSA-AES256-GCM-SHA384"
          "ECDHE-RSA-AES256-GCM-SHA384"
          "ECDHE-ECDSA-CHACHA20-POLY1305"
          "ECDHE-RSA-CHACHA20-POLY1305"
        ];
        description = ''
          List of available cipher suites to choose from when negotiating TLS sessions.

          :::{.warn}
          This option only handles cipher suites up to TLSv1.2. Use
          `ssl_conf_command CipherSuites` to configure TLSv1.3 cipher suites.
          :::
        '';
      };

      sslProtocols = mkOption {
        type = types.str;
        default = "TLSv1.2 TLSv1.3";
        example = "TLSv1.3";
        description = "Allowed TLS protocol versions.";
      };

      proxyResolveWhileRunning = mkOption {
        type = types.bool;
        default = false;
        description = ''
          Resolves domains of proxyPass targets at runtime and not only at startup.
          This can be used as a workaround if nginx fails to start because of not-yet-working DNS.

          :::{.warn}
          `services.nginx.resolver` must be set for this option to work.
          :::
        '';
      };

      uwsgiResolveWhileRunning = mkOption {
        type = types.bool;
        default = false;
        description = ''
          Resolves domains of uwsgi targets at runtime
          and not only at start, you have to set
          services.nginx.resolver, too.
        '';
      };

      mapHashBucketSize = mkOption {
        type = types.nullOr (types.ints.positive);
        default = null;
        description = ''
          Sets the bucket size for the map variables hash tables. Default
          value depends on the processor’s cache line size.

          Refer to [the nginx docs on hashes](https://nginx.org/en/docs/hash.html)
          for more information.
        '';
      };

      mapHashMaxSize = mkOption {
        type = types.nullOr types.ints.positive;
        default = null;
        description = ''
          Sets the maximum size of the map variables hash tables.
        '';
      };

      serverNamesHashBucketSize = mkOption {
        type = types.nullOr types.ints.positive;
        default = null;
        description = ''
          Sets the bucket size for the server names hash tables. Default
          value depends on the processor’s cache line size.
        '';
      };

      serverNamesHashMaxSize = mkOption {
        type = types.nullOr types.ints.positive;
        default = null;
        description = ''
          Sets the maximum size of the server names hash tables.
        '';
      };

      typesHashMaxSize = mkOption {
        type = types.ints.positive;
        default = if cfg.defaultMimeTypes == "${pkgs.mailcap}/etc/nginx/mime.types" then 2688 else 1024;
        defaultText = literalExpression ''if config.services.nginx.defaultMimeTypes == "''${pkgs.mailcap}/etc/nginx/mime.types" then 2688 else 1024'';
        description = ''
          Sets the maximum size of the types hash tables (`types_hash_max_size`).
          It is recommended that the minimum size possible size is used.
          If {option}`recommendedOptimisation` is disabled, nginx would otherwise
          fail to start since the mailmap `mime.types` database has more entries
          than the nginx default value 1024.
        '';
      };

      proxyCachePath = mkOption {
        type = types.attrsOf (
          types.submodule (
            { ... }:
            {
              options = {
                enable = mkEnableOption "this proxy cache path entry";

                keysZoneName = mkOption {
                  type = types.str;
                  default = "cache";
                  example = "my_cache";
                  description = "Set name to shared memory zone.";
                };

                keysZoneSize = mkOption {
                  type = types.str;
                  default = "10m";
                  example = "32m";
                  description = "Set size to shared memory zone.";
                };

                levels = mkOption {
                  type = types.str;
                  default = "1:2";
                  example = "1:2:2";
                  description = ''
                    The levels parameter defines structure of subdirectories in cache: from
                    1 to 3, each level accepts values 1 or 2. Can be used any combination of
                    1 and 2 in these formats: x, x:x and x:x:x.
                  '';
                };

                useTempPath = mkOption {
                  type = types.bool;
                  default = false;
                  example = true;
                  description = ''
                    Nginx first writes files that are destined for the cache to a temporary
                    storage area, and the use_temp_path=off directive instructs Nginx to
                    write them to the same directories where they will be cached. Recommended
                    that you set this parameter to off to avoid unnecessary copying of data
                    between file systems.
                  '';
                };

                inactive = mkOption {
                  type = types.str;
                  default = "10m";
                  example = "1d";
                  description = ''
                    Cached data that has not been accessed for the time specified by
                    the inactive parameter is removed from the cache, regardless of
                    its freshness.
                  '';
                };

                maxSize = mkOption {
                  type = types.str;
                  default = "1g";
                  example = "2048m";
                  description = "Set maximum cache size";
                };
              };
            }
          )
        );
        default = { };
        description = ''
          Configure a proxy cache path entry.
          See <https://nginx.org/en/docs/http/ngx_http_proxy_module.html#proxy_cache_path> for documentation.
        '';
      };

      resolver = mkOption {
        type = types.submodule {
          options = {
            addresses = mkOption {
              type = types.listOf types.str;
              default = [ ];
              example = literalExpression ''[ "[::1]" "127.0.0.1:5353" ]'';
              description = "List of resolvers to use";
            };
            valid = mkOption {
              type = types.str;
              default = "";
              example = "30s";
              description = ''
                By default, nginx caches answers using the TTL value of a response.
                An optional valid parameter allows overriding it
              '';
            };
            ipv4 = mkOption {
              type = types.bool;
              default = true;
              description = ''
                By default, nginx will look up both IPv4 and IPv6 addresses while resolving.
                If looking up of IPv4 addresses is not desired, the ipv4=off parameter can be
                specified.
              '';
            };
            ipv6 = mkOption {
              type = types.bool;
              default = config.networking.enableIPv6;
              defaultText = lib.literalExpression "config.networking.enableIPv6";
              description = ''
                By default, nginx will look up both IPv4 and IPv6 addresses while resolving.
                If looking up of IPv6 addresses is not desired, the ipv6=off parameter can be
                specified.
              '';
            };
          };
        };
        description = ''
          Configures name servers used to resolve names of upstream servers into addresses
        '';
        default = { };
      };

      upstreams = mkOption {
        type = types.attrsOf (
          types.submodule {
            options = {
              servers = mkOption {
                type = types.attrsOf (
                  types.submodule {
                    freeformType = types.attrsOf (
                      types.oneOf [
                        types.bool
                        types.int
                        types.str
                      ]
                    );
                    options = {
                      weight = mkOption {
                        type = types.nullOr types.ints.positive;
                        default = null;
                        description = ''
                          Sets the weight of the server, by default, 1.
                        '';
                      };
                      max_conns = mkOption {
                        type = types.nullOr types.ints.unsigned;
                        default = null;
                        description = ''
                          Limits the maximum number of simultaneous active connections to the proxied
                          server. Default value is zero, meaning there is no limit. If the server
                          group does not reside in the shared memory, the limitation works per each
                          worker process.
                        '';
                      };
                      max_fails = mkOption {
                        type = types.nullOr types.ints.unsigned;
                        default = null;
                        description = ''
                          Sets the number of unsuccessful attempts to communicate with the server
                          that should happen in the duration set by the {option}`fail_timeout`
                          parameter to consider the server unavailable for a duration also set by
                          the {option}`fail_timeout` parameter. By default, the number of
                          unsuccessful attempts is set to 1. The zero value disables the accounting
                          of attempts.
                        '';
                      };
                      fail_timeout = mkOption {
                        type = types.nullOr types.str;
                        default = null;
                        example = "30s";
                        description = ''
                          Sets the time during which the specified number of unsuccessful attempts
                          to communicate with the server should happen to consider the server
                          unavailable; and the period of time the server will be considered
                          unavailable. By default, the parameter is set to 10 seconds.
                        '';
                      };
                      backup = mkOption {
                        type = types.bool;
                        default = false;
                        description = ''
                          Marks the server as a backup server. It will be passed
                          requests when the primary servers are unavailable.

                          The parameter cannot be used along with the hash, ip_hash,
                          and random load balancing methods.
                        '';
                      };
                      down = mkOption {
                        type = types.bool;
                        default = false;
                        description = ''
                          Marks the server as permanently unavailable.
                        '';
                      };
                      resolve = mkOption {
                        type = types.bool;
                        default = false;
                        description = ''
                          Monitors changes of the IP addresses that correspond to a domain name of
                          the server, and automatically modifies the upstream configuration without
                          the need of restarting nginx. The server group must reside in the shared
                          memory.

                          In order for this parameter to work, the
                          [resolver](https://nginx.org/en/docs/http/ngx_http_core_module.html#resolver)
                          directive must be specified in the http block or in the corresponding
                          upstream block.
                        '';
                      };
                      service = mkOption {
                        type = types.nullOr types.str;
                        default = null;
                        example = "http";
                        description = ''
                          Enables resolving of DNS SRV records and sets the service name. In order
                          for this parameter to work, it is necessary to specify the
                          {option}`resolve` parameter for the server and specify a hostname without
                          a port number.
                        '';
                      };
                      route = mkOption {
                        type = types.nullOr types.str;
                        default = null;
                        description = ''
                          Sets the server route name.
                        '';
                      };
                      drain = mkOption {
                        type = types.bool;
                        default = false;
                        description = ''
                          Puts the server into the "draining" mode. In this mode, only requests
                          bound to the server will be proxied to it.
                        '';
                      };
                    };
                  }
                );
                description = ''
                  Defines the address and other parameters of the upstream servers.
                  See [the documentation](https://nginx.org/en/docs/http/ngx_http_upstream_module.html#server)
                  for the available parameters.
                '';
                default = { };
                example = lib.literalMD "see [](#opt-services.nginx.upstreams)";
              };
              extraConfig = mkOption {
                type = types.lines;
                default = "";
                description = ''
                  These lines go to the end of the upstream verbatim.
                '';
              };
            };
          }
        );
        description = ''
          Defines a group of servers to use as proxy target.
        '';
        default = { };
        example = {
          "backend" = {
            servers = {
              "backend1.example.com:8080" = {
                weight = 5;
              };
              "backend2.example.com" = {
                max_fails = 3;
                fail_timeout = "30s";
              };
              "backend3.example.com" = { };
              "backup1.example.com" = {
                backup = true;
              };
              "backup2.example.com" = {
                backup = true;
              };
            };
            extraConfig = ''
              keepalive 16;
            '';
          };
          "memcached" = {
            servers."unix:/run/memcached/memcached.sock" = { };
          };
        };
      };

      virtualHosts = mkOption {
        type = types.attrsOf (
          types.submodule (
            import ./vhost-options.nix {
              inherit config lib;
            }
          )
        );
        default = {
          localhost = { };
        };
        example = literalExpression ''
          {
            "hydra.example.com" = {
              forceSSL = true;
              enableACME = true;
              locations."/" = {
                proxyPass = "http://localhost:3000";
              };
            };
          };
        '';
        description = "Declarative vhost config";
      };

      checkConfig = {
        enable = lib.mkEnableOption "check the resulting config with gixy" // {
          default = true;
        };

        skips = lib.mkOption {
          type = types.listOf types.str;
          default = [
            "default_server_flag"
            # open_file_cache vs stat syscalls
            "try_files_is_evil_too"
            # not proxy buffering is sensible for some services
            "proxy_buffering_off"
            # we provide recent enough openssl versions
            "ssl_ecdh_curve"
          ];
          example = [ "version_disclosure" ];
          description = ''
            List of gixy checks to skip.

            Check {command}`gixy --help` for available plugins.
          '';
        };

        extraArgs = lib.mkOption {
          type = types.attrs;
          default = { };
          example = {
            debug = true;
          };
          description = ''
            Extra arguments passed to gixy.

            Check {command}`gixy --help` for possible flags.
          '';
        };
      };
    };
  };

  imports = [
    (mkRemovedOptionModule [ "services" "nginx" "sslDhparam" ] ''
      DHE cipher suites have been removed from the default nginx cipher list.

      No additional configuration is required as ECDHE is used by default already.

      If you wish to use Hybrid PQ key exchange, you can set services.nginx.recommendedTlsSettings = true.
    '')
    (mkRemovedOptionModule [ "services" "nginx" "stateDir" ] ''
      The Nginx log directory has been moved to /var/log/nginx, the cache directory
      to /var/cache/nginx. The option services.nginx.stateDir has been removed.
    '')
    (mkRenamedOptionModule
      [ "services" "nginx" "proxyCache" "inactive" ]
      [ "services" "nginx" "proxyCachePath" "" "inactive" ]
    )
    (mkRenamedOptionModule
      [ "services" "nginx" "proxyCache" "useTempPath" ]
      [ "services" "nginx" "proxyCachePath" "" "useTempPath" ]
    )
    (mkRenamedOptionModule
      [ "services" "nginx" "proxyCache" "levels" ]
      [ "services" "nginx" "proxyCachePath" "" "levels" ]
    )
    (mkRenamedOptionModule
      [ "services" "nginx" "proxyCache" "keysZoneSize" ]
      [ "services" "nginx" "proxyCachePath" "" "keysZoneSize" ]
    )
    (mkRenamedOptionModule
      [ "services" "nginx" "proxyCache" "keysZoneName" ]
      [ "services" "nginx" "proxyCachePath" "" "keysZoneName" ]
    )
    (mkRenamedOptionModule
      [ "services" "nginx" "proxyCache" "enable" ]
      [ "services" "nginx" "proxyCachePath" "" "enable" ]
    )
    (mkRemovedOptionModule [ "services" "nginx" "recommendedZstdSettings" ] ''
      The zstd module for Nginx has known bugs and is not maintained well. It is thus not
      generally recommend to use it. You may enable anyway by setting
      `services.nginx.experimentalZstdSettings` which adds the same configuration as the
      removed option.
    '')
    (mkRemovedOptionModule [ "services" "nginx" "encryptedClientHello" "enable" ] ''
      The enable toggle for ECH has been removed. Adding ECH configurations to
      `sevices.nginx.echConfigurations` is now sufficient.
    '')
    (mkRemovedOptionModule [ "services" "nginx" "encryptedClientHello" "configFile" ] ''
      The nginx module now supports multiple ECH configurations. Migrate your existing
      configuration into `services.nginx.echConfigurations`.
    '')
    (mkRemovedOptionModule [ "services" "nginx" "encryptedClientHello" "publicName" ] ''
      The nginx module now supports multiple ECH configurations. Migrate your existing
      configuration into `services.nginx.echConfigurations`.
    '')
    (mkRenamedOptionModule
      [ "services" "nginx" "validateConfigFile" ]
      [ "services" "nginx" "checkConfig" "enable" ]
    )
  ];

  config = mkIf cfg.enable {
    assertions =
      let
        hostOrAliasIsNull = l: l.root == null || l.alias == null;
      in
      [
        {
          assertion = all (host: all hostOrAliasIsNull (attrValues host.locations)) (attrValues virtualHosts);
          message = "Only one of nginx root or alias can be specified on a location.";
        }

        {
          assertion = all (
            host:
            with host;
            count id [
              addSSL
              onlySSL
              forceSSL
              rejectSSL
            ] <= 1
          ) (attrValues virtualHosts);
          message = ''
            Options services.nginx.service.virtualHosts.<name>.addSSL,
            services.nginx.virtualHosts.<name>.onlySSL,
            services.nginx.virtualHosts.<name>.forceSSL and
            services.nginx.virtualHosts.<name>.rejectSSL are mutually exclusive.
          '';
        }

        {
          assertion = all (host: !(host.enableACME && host.useACMEHost != null)) (attrValues virtualHosts);
          message = ''
            Options services.nginx.service.virtualHosts.<name>.enableACME and
            services.nginx.virtualHosts.<name>.useACMEHost are mutually exclusive.
          '';
        }

        {
          assertion = all (
            host:
            all (location: !(location.proxyPass != null && location.uwsgiPass != null)) (
              attrValues host.locations
            )
          ) (attrValues virtualHosts);
          message = ''
            Options services.nginx.service.virtualHosts.<name>.proxyPass and
            services.nginx.virtualHosts.<name>.uwsgiPass are mutually exclusive.
          '';
        }

        {
          # The idea is to understand whether there is a virtual host with a listen configuration
          # that requires ACME configuration but has no HTTP listener which will make deterministically fail
          # this operation.
          # Options' priorities are the following at the moment:
          # listen (vhost) > defaultListen (server) > listenAddresses (vhost) > defaultListenAddresses (server)
          assertion =
            let
              hasAtLeastHttpListener =
                listenOptions:
                any (
                  listenLine: if listenLine ? proxyProtocol then !listenLine.proxyProtocol else true
                ) listenOptions;
              hasAtLeastDefaultHttpListener =
                if cfg.defaultListen != [ ] then
                  hasAtLeastHttpListener cfg.defaultListen
                else
                  (cfg.defaultListenAddresses != [ ]);
            in
            all (
              host:
              let
                hasAtLeastVhostHttpListener =
                  if host.listen != [ ] then hasAtLeastHttpListener host.listen else (host.listenAddresses != [ ]);
                vhostAuthority = host.listen != [ ] || (cfg.defaultListen == [ ] && host.listenAddresses != [ ]);
              in
              # Either vhost has precedence and we need a vhost specific http listener
              # Either vhost set nothing and inherit from server settings
              host.enableACME
              -> (
                (vhostAuthority && hasAtLeastVhostHttpListener)
                || (!vhostAuthority && hasAtLeastDefaultHttpListener)
              )
            ) (attrValues virtualHosts);
          message = ''
            services.nginx.virtualHosts.<name>.enableACME requires a HTTP listener
            to answer to ACME requests.
          '';
        }

        {
          assertion = cfg.resolver.ipv4 || cfg.resolver.ipv6;
          message = ''
            At least one of services.nginx.resolver.ipv4 and services.nginx.resolver.ipv6 must be true.
          '';
        }
      ]
      ++ map (
        name:
        mkCertOwnershipAssertion {
          cert = config.security.acme.certs.${name};
          groups = config.users.groups;
          services = [
            config.systemd.services.nginx
          ]
          ++ lib.optional (
            cfg.enableReload || vhostCertNames != [ ]
          ) config.systemd.services.nginx-config-reload;
        }
      ) vhostCertNames;

    services.nginx.additionalModules =
      optional cfg.recommendedBrotliSettings pkgs.nginxModules.brotli
      ++ lib.optional cfg.experimentalZstdSettings pkgs.nginxModules.zstd;

    services.nginx.virtualHosts.localhost = mkIf cfg.statusPage {
      serverAliases = [ "127.0.0.1" ] ++ lib.optional config.networking.enableIPv6 "[::1]";
      listenAddresses = lib.mkDefault (
        [
          "0.0.0.0"
        ]
        ++ lib.optional enableIPv6 "[::]"
      );
      locations."/nginx_status" = {
        extraConfig = ''
          stub_status on;
          access_log off;
          allow 127.0.0.1;
          ${optionalString enableIPv6 "allow ::1;"}
          deny all;
        '';
      };
    };

    systemd.services = {
      nginx = {
        description = "Nginx Web Server";
        wantedBy = [ "multi-user.target" ];
        wants = lib.optionals (!cfg.enableReload) (
          concatLists (map (certName: [ "acme-${certName}.service" ]) vhostCertNames)
        );
        after = [
          "network.target"
        ]
        # Ensure nginx runs with baseline certificates in place.
        ++ lib.optionals (!cfg.enableReload) (map (certName: "acme-${certName}.service") vhostCertNames);
        # Ensure nginx runs (with current config) before the actual ACME jobs run
        before = lib.optionals (!cfg.enableReload) (
          map (certName: "acme-order-renew-${certName}.service") vhostCertNames
        );
        stopIfChanged = false;
        preStart = ''
          ${cfg.preStart}

          ${lib.concatMapStringsSep "\n" (configuration: ''
            if [ ! -e ${lib.escapeShellArg configuration.configFile} ]; then
              ${
                if (configuration.publicName != null) then
                  ''
                    (
                      umask 077
                      ${lib.getExe pkgs.openssl_4_1} ech \
                        -public_name ${lib.escapeShellArg configuration.publicName} \
                        -out ${lib.escapeShellArg configuration.configFile}
                    )
                  ''
                else
                  ''
                    echo "ECH config file at ${lib.escapeShellArg configuration.configFile} is missing and cannot be generated because `publicName` is not set." >&2
                    exit 1
                  ''
              }
            fi
          '') cfg.echConfigurations}

          ${execCommand} -t
        '';

        startLimitIntervalSec = 60;
        serviceConfig = {
          ExecStart = execCommand;
          ExecReload = [
            "${execCommand} -t"
            "${pkgs.coreutils}/bin/kill -HUP $MAINPID"
          ];
          Restart = "always";
          RestartSec = "10s";
          # User and group
          User = cfg.user;
          Group = cfg.group;
          # Runtime directory and mode
          RuntimeDirectory = "nginx";
          RuntimeDirectoryMode = "0750";
          # Cache directory and mode
          CacheDirectory = "nginx";
          CacheDirectoryMode = "0750";
          # Logs directory and mode
          LogsDirectory = "nginx";
          LogsDirectoryMode = "0750";
          # State directory and mode
          StateDirectory = "nginx";
          StateDirectoryMode = "0700";
          # Proc filesystem
          ProcSubset = "pid";
          ProtectProc = "invisible";
          # New file permissions
          UMask = "0027"; # 0640 / 0750
          # Capabilities
          AmbientCapabilities = [
            "CAP_NET_BIND_SERVICE"
            "CAP_SYS_RESOURCE"
          ]
          ++ optionals cfg.enableQuicBPF [
            "CAP_SYS_ADMIN"
            "CAP_NET_ADMIN"
          ];
          CapabilityBoundingSet = [
            "CAP_NET_BIND_SERVICE"
            "CAP_SYS_RESOURCE"
          ]
          ++ optionals cfg.enableQuicBPF [
            "CAP_SYS_ADMIN"
            "CAP_NET_ADMIN"
          ];
          # Security
          NoNewPrivileges = true;
          # Sandboxing (sorted by occurrence in https://www.freedesktop.org/software/systemd/man/systemd.exec.html)
          ProtectSystem = "strict";
          ProtectHome = mkDefault true;
          PrivateTmp = true;
          PrivateDevices = true;
          ProtectHostname = true;
          ProtectClock = true;
          ProtectKernelTunables = true;
          ProtectKernelModules = true;
          ProtectKernelLogs = true;
          ProtectControlGroups = true;
          RestrictAddressFamilies = [
            "AF_UNIX"
            "AF_INET"
            "AF_INET6"
          ];
          RestrictNamespaces = true;
          LockPersonality = true;
          MemoryDenyWriteExecute = false; # for pcre2 & several plugins
          RestrictRealtime = true;
          RestrictSUIDSGID = true;
          RemoveIPC = true;
          PrivateMounts = true;
          # System Call Filtering
          SystemCallArchitectures = "native";
          SystemCallFilter = [
            "~@cpu-emulation @debug @keyring @mount @obsolete @privileged @setuid"
          ]
          ++ optionals cfg.enableQuicBPF [ "bpf" ];
        };
      };

      # This service waits for all certificates to be available
      # before reloading nginx configuration.
      # sslTargets are added to wantedBy + before
      # which allows the acme-order-renew-$cert.service to signify the successful updating
      # of certs end-to-end.
      nginx-config-reload =
        let
          sslServices = map (certName: "acme-${certName}.service") vhostCertNames;
          sslOrderRenewServices = map (certName: "acme-order-renew-${certName}.service") vhostCertNames;
        in
        mkIf (cfg.enableReload || vhostCertNames != [ ]) {
          wants = optionals cfg.enableReload [ "nginx.service" ];
          # Reload config directly after the self-signed certificates have been requested
          # This is required for HTTP-01 ACME challenges, as the vHost with `.well-known/acme-challenge`
          # must already exist. Another reload with the actual certificate is triggered
          # with `security.acme.certs.<...>.reloadServices`
          wantedBy = [ "multi-user.target" ] ++ optionals cfg.enableReload sslServices;
          after = optionals cfg.enableReload sslServices;
          before = optionals cfg.enableReload sslOrderRenewServices;
          restartTriggers = optionals cfg.enableReload [ configFile ];
          # Block reloading if not all certs exist yet.
          # Happens when config changes add new vhosts/certs.
          unitConfig = {
            ConditionPathExists = optionals (vhostCertNames != [ ]) (
              map (certName: certs.${certName}.directory + "/fullchain.pem") vhostCertNames
            );
            # Disable rate limiting for this, because it may be triggered quickly a bunch of times
            # if a lot of certificates are renewed in quick succession. The reload itself is cheap,
            # so even doing a lot of them in a short burst is fine.
            # FIXME: there's probably a better way to do this.
            StartLimitIntervalSec = 0;
          };
          serviceConfig = {
            Type = "oneshot";
            TimeoutSec = 60;
            ExecCondition = "/run/current-system/systemd/bin/systemctl -q is-active nginx.service";
            ExecStart = "/run/current-system/systemd/bin/systemctl reload nginx.service";
          };
        };
    }
    # When reload is enabled, add the systemd dependency to the acme unit to prevent restarts
    # of the nginx.service unit.
    # This needs to be here, because of how switch-to-configuration works in the case that nginx.service
    # is not started at the moment where new certificates are requested.
    # Configuring this relationship in nginx.service would lead to s-t-c restarting nginx.service
    # when a new certificate is added, as it will restart a unit when their direct unit properties,
    # including After and Wants, change.
    // lib.optionalAttrs cfg.enableReload (
      lib.listToAttrs (
        map (
          name:
          lib.nameValuePair "acme-${name}" {
            before = [ "nginx.service" ];
            wantedBy = [ "nginx.service" ];
          }
        ) vhostCertNames
      )
    );

    environment.etc."nginx/nginx.conf".source = configFile;

    security.acme.certs =
      let
        # Here are two cases:
        # - when no `useACMEHost` is set, the `serverName` acme certificate is the primary name and we need to configure it
        # - when `useACMEHost` is set, this is also the primary name and we only need to configure the reloadServices property
        acmePairs =
          map (
            vhostConfig:
            let
              hasRoot = vhostConfig.acmeRoot != null;
            in
            nameValuePair vhostConfig.serverName {
              reloadServices = [ "nginx.service" ];
              group = mkDefault cfg.group;
              # if acmeRoot is null inherit config.security.acme
              # Since config.security.acme.certs.<cert>.webroot's own default value
              # should take precedence set priority higher than mkOptionDefault
              webroot = mkOverride (if hasRoot then 1000 else 2000) vhostConfig.acmeRoot;
              # Also nudge dnsProvider to null in case it is inherited
              dnsProvider = mkOverride (if hasRoot then 1000 else 2000) null;
              extraDomainNames = vhostConfig.serverAliases;
              # Filter for enableACME-only vhosts. Don't want to create dud certs
            }
          ) (filter (vhostConfig: vhostConfig.useACMEHost == null) acmeEnabledVhosts)
          ++ map (
            vhostConfig:
            nameValuePair vhostConfig.useACMEHost {
              reloadServices = [ "nginx.service" ];
            }
          ) (filter (vhostConfig: vhostConfig.useACMEHost != null) acmeEnabledVhosts);
      in
      listToAttrs acmePairs;

    users.users = optionalAttrs (cfg.user == "nginx") {
      nginx = {
        group = cfg.group;
        isSystemUser = true;
        uid = config.ids.uids.nginx;
      };
    };

    users.groups = optionalAttrs (cfg.group == "nginx") {
      nginx.gid = config.ids.gids.nginx;
    };

    boot.kernelModules = optional (versionAtLeast config.boot.kernelPackages.kernel.version "4.17") "tls";

    # do not delete the default temp directories created upon nginx startup
    systemd.tmpfiles.rules = [
      "X /tmp/systemd-private-%b-nginx.service-*/tmp/nginx_*"
    ];

    services.logrotate.settings.nginx = mapAttrs (_: mkDefault) {
      files = [ "/var/log/nginx/*.log" ];
      frequency = "weekly";
      su = "${cfg.user} ${cfg.group}";
      rotate = 26;
      compress = true;
      delaycompress = true;
      # Run postrotate script only once after rotation of all log files:
      sharedscripts = true;
      # systemd picks the process to signal. nginx writes its PID once it handles signals,
      # so a non-empty PID file only shows that nginx is ready (nginx -t leaves it empty).
      postrotate = ''
        if ${config.systemd.package}/bin/systemctl --quiet is-active nginx.service && [ -s /run/nginx/nginx.pid ]; then
          ${config.systemd.package}/bin/systemctl kill --kill-whom=main --signal=USR1 nginx.service
        fi
      '';
    };
  };
  meta.maintainers = [
    lib.maintainers.leona
    lib.maintainers.ma27
  ];
}
