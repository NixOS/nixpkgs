{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.services.openfire;

  format = pkgs.formats.xml { };

  # One directory per version, so that a version never opens the state of another: a new
  # one starts from a copy, and a rollback is deploying the previous package again.
  stateDir = "/var/lib/openfire/${cfg.package.version}";

  # The document is rendered once, in the store; the placeholders of the secrets
  # are replaced in the state directory when the service starts.
  document = format.generate "openfire.xml" { jive = cfg.settings; };

  # Jars of the plugins, in the layout they are installed in by `mk-plugin.nix`.
  pluginJars = lib.concatMapStrings (plugin: " ${plugin}/opt/plugins/*.jar") cfg.plugins;

  # Plugins whose descriptor declares a newer server than the configured one. A package that
  # does not come from `mk-plugin.nix` has no minimum, and is taken as compatible rather than
  # refused on a guess.
  incompatiblePlugins = lib.filter (
    plugin: !(lib.versionAtLeast cfg.package.version (plugin.minServerVersion or "0"))
  ) cfg.plugins;
in
{
  options.services.openfire = {
    enable = lib.mkEnableOption "the Openfire XMPP server";

    package = lib.mkOption {
      type = lib.types.package;
      default = pkgs.openfire;
      defaultText = lib.literalExpression "pkgs.openfire";
      description = ''
        The Openfire package to use. The state directory is named after its version,
        so that a change of package starts from the state of the previous version.
      '';
    };

    plugins = lib.mkOption {
      type = lib.types.listOf lib.types.package;
      default = [ ];
      description = ''
        Plugins to load, each a package that installs its jars into `$out/opt/plugins`,
        such as {package}`pkgs.openfire-rest-api-plugin`.

        A plugin declares in its descriptor the oldest server it works with, and the module
        refuses one that needs a newer server than {option}`services.openfire.package`, since
        a jar compiled against a newer API does not load. Plugins that declare nothing are
        taken as they are.

        The plugins that are installed through the administration console are kept in
        the state directory across restarts and upgrades; those selected here are linked
        over them on every start, so a plugin of this option prevails over the jar of the
        same name that the console installed.
      '';
      example = lib.literalExpression ''
        with pkgs; [
          openfire-rest-api-plugin
          openfire-galene-plugin
        ]
      '';
    };

    settings = lib.mkOption {
      type = format.type;
      default = { };
      description = ''
        The `openfire.xml` configuration, as the children of its `<jive>` element.
        The server rewrites the file when it saves the properties of the administration
        console, so the settings of the deployment are installed again on every start
        unless {option}`services.openfire.overwriteConfig` is disabled.
      '';
    };

    port = lib.mkOption {
      type = lib.types.port;
      default = 9090;
      description = "Port of the administration console.";
    };

    securePort = lib.mkOption {
      type = lib.types.port;
      default = 9091;
      description = "Port of the administration console over TLS.";
    };

    clientPort = lib.mkOption {
      type = lib.types.port;
      default = 5222;
      description = "Port of the client-to-server connection of XMPP.";
    };

    openFirewall = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = "Whether to open the ports of the server in the firewall.";
    };

    overwriteConfig = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = ''
        Whether to install the configuration into the state directory on every start,
        discarding the changes made in the administration console.
      '';
    };

    autoUpdateState = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = ''
        Whether to copy the state of the previous version into the state directory of
        this one when it starts for the first time.

        The previous state directory is never modified. See the
        [upgrade guide](https://download.igniterealtime.org/openfire/docs/latest/documentation/upgrade-guide.html).
      '';
    };
  };

  config = lib.mkIf cfg.enable {
    # A jar compiled against a newer API than the server's does not load.
    assertions = [
      {
        assertion = incompatiblePlugins == [ ];
        message = ''
          The Openfire of `services.openfire.package` is ${cfg.package.version}, and these
          plugins of `services.openfire.plugins` need a newer server, as the
          `<minServerVersion>` of their descriptor declares:

          ${lib.concatMapStringsSep "\n" (
            plugin: "  - ${plugin.pname} ${plugin.version} needs ${plugin.minServerVersion}"
          ) incompatiblePlugins}

          Raise `services.openfire.package` to a server of that version, or drop them.
        '';
      }
    ];

    # The defaults are written next to the elements they default, so that a deployment
    # overrides them in the same option.
    services.openfire.settings = {
      autosetup = {
        run = lib.mkDefault "true";
        locale = lib.mkDefault "en";
        xmpp = {
          domain = lib.mkDefault "localhost";
          fqdn = lib.mkDefault "localhost";
          auth.anonymous = lib.mkDefault "true";
          socket.ssl.active = lib.mkDefault "true";
        };
        # Openfire takes the first sixteen bytes as the AES key and pads a shorter value from
        # a built-in default, so a longer one only matters by those bytes.
        encryption = {
          algorithm = lib.mkDefault "AES";
          key = lib.mkDefault "__encryption-key__";
        };
        database.mode = lib.mkDefault "embedded";
        admin = {
          email = lib.mkDefault "admin@example.com";
          password = lib.mkDefault "__admin-password__";
        };
        authprovider.mode = lib.mkDefault "default";
      };
      adminConsole = {
        port = lib.mkDefault (toString cfg.port);
        securePort = lib.mkDefault (toString cfg.securePort);
        interface = lib.mkDefault "0.0.0.0";
      };
      # The setup of the server reads `autosetup.locale` and the server reads the top-level
      # `locale`, so both are set.
      locale = lib.mkDefault "en";
      connectionProvider.className = lib.mkDefault "org.jivesoftware.database.EmbeddedConnectionProvider";
    };

    networking.firewall.allowedTCPPorts = lib.mkIf cfg.openFirewall [
      cfg.port
      cfg.securePort
      cfg.clientPort
    ];

    users.groups.openfire = { };
    users.users.openfire = {
      isSystemUser = true;
      group = "openfire";
      home = "/var/lib/openfire";
    };

    systemd.services.openfire = {
      description = "Openfire XMPP server";
      wantedBy = [ "multi-user.target" ];
      after = [ "network.target" ];

      # `openfire.sh` uses the home of the server when it is set, and searches for it
      # otherwise, which would find a read-only tree of the store.
      environment = {
        OPENFIRE_HOME = stateDir;
        OPENFIRE_DOCUMENT = document;
        OVERWRITE_CONFIG = lib.optionalString cfg.overwriteConfig "1";
      };

      path = with pkgs; [
        coreutils
        gnugrep
        gnused
        replace-secret
      ];

      serviceConfig = {
        Type = "simple";
        ExecStart = "${cfg.package}/bin/openfire.sh";
        User = "openfire";
        Group = "openfire";
        WorkingDirectory = stateDir;
        StateDirectory = "openfire/${cfg.package.version}";
        # The state directory holds the database and the keystores.
        StateDirectoryMode = "0700";
        Restart = "always";
        RestartSec = 1;
        # Openfire keeps a socket per client session, so the default limit of 1024 open
        # files is reached by a modest number of connections.
        LimitNOFILE = 50000;
        # The server exits with 143 on SIGTERM, which would be reported as a failure.
        SuccessExitStatus = 143;
        # The server needs nothing beyond its state directory and its ports, so the rest of
        # the system is out of its reach. `MemoryDenyWriteExecute` is absent because the JIT
        # of the JVM writes and executes pages; what else the test still counts is the network
        # of the server and the device ACL that `PrivateDevices` keeps.
        NoNewPrivileges = true;
        SystemCallArchitectures = "native";
        # `@privileged` has to stay: the pre-start runs `sed --in-place`, whose C library
        # calls `fchown` when it replaces a file. The server itself never tunes its scheduler
        # or its limits, hence the denied `@resources`.
        SystemCallFilter = [
          "@system-service"
          "~@resources"
        ];
        # Besides TCP and UDP over IPv4 and IPv6: `AF_NETLINK` is how `getifaddrs(3)` reads
        # the interfaces, which the administration console commands and the file transfer
        # proxy ask for, and how `nss-myhostname` resolves the hostname; `AF_UNIX` is how the
        # name service switch reaches the modules that systemd serves. Without them the
        # lookups fall through to `files` and `dns`, so only the features that need the
        # interfaces would fail.
        RestrictAddressFamilies = [
          "AF_INET"
          "AF_INET6"
          "AF_NETLINK"
          "AF_UNIX"
        ];
        # Nothing the server does needs a capability: its ports are above 1024.
        # The empty string is how a unit says "the empty set" — an empty list would
        # render no line at all.
        CapabilityBoundingSet = [ "" ];
        LockPersonality = true;
        PrivateDevices = true;
        # A user namespace of its own: the server sees the other users of the machine as
        # nobody, while its state directory keeps the ownership of the host.
        PrivateUsers = true;
        PrivateTmp = true;
        ProtectClock = true;
        ProtectControlGroups = true;
        ProtectHome = true;
        ProtectHostname = true;
        ProtectKernelLogs = true;
        ProtectKernelModules = true;
        ProtectKernelTunables = true;
        ProtectProc = "invisible";
        # The JVM reads the memory of the machine from `sysinfo(2)`, not from `/proc/meminfo`.
        ProcSubset = "pid";
        ProtectSystem = "strict";
        RemoveIPC = true;
        RestrictNamespaces = true;
        RestrictRealtime = true;
        RestrictSUIDSGID = true;
        UMask = "0077";
        # The two secrets are credentials of the system credential store, so they are not in
        # this closure: `openfire.admin-password` and `openfire.encryption-key` are files of
        # `/etc/credstore` or `/run/credstore`, or of `/usr/lib/credstore` to build them in.
        # They must hold the value and nothing else, or the newline becomes part of the
        # password.
        ImportCredential = [
          "openfire.admin-password"
          "openfire.encryption-key"
        ];
      };

      preStart = ''
        set -eu
        # A pattern that matches nothing expands to nothing, so the loops below do not test for
        # it. `set -f` would not do: it turns the patterns off and leaves them as literals.
        shopt -s nullglob

        stateDir=${stateDir}
        stateConfig=$stateDir/conf/openfire.xml
        package=${cfg.package}/opt
      ''
      # A version takes the state of the newest sibling directory when it starts for the
      # first time, which its missing `conf` tells.
      + ''
        previous=
        if [ ! -e "$stateDir/conf" ]; then
          siblings=
          for candidate in /var/lib/openfire/*/; do
            if [ "$candidate" = "$stateDir/" ]; then
              continue
            fi
            siblings="$siblings $candidate"
          done
          # The names are versions, so the highest one is the newest state.
          previous="$(printf '%s\n' $siblings | sort --version-sort | tail --lines=1)"
        fi
        if [ -n "$previous" ]; then
          ${
            if cfg.autoUpdateState then
              ''
                echo "Copying the state of $(basename "$previous") into $stateDir"
                mkdir --parents "$stateDir/conf" "$stateDir/resources"

                if [ -e "$previous/conf" ]; then
                  cp --archive "$previous/conf/." "$stateDir/conf/"
                fi
                if [ -e "$previous/resources/security" ]; then
                  cp --archive "$previous/resources/security" "$stateDir/resources/"
                fi
                if [ -e "$previous/embedded-db" ]; then
                  cp --archive "$previous/embedded-db" "$stateDir/"
                fi

                # The jars that the administration console installed are state as well,
                # unlike the links of the packages, which are made again from the manifest.
                mkdir -p "$stateDir/plugins"
                for jar in "$previous"/plugins/*.jar; do
                  if [ -L "$jar" ] || [ ! -f "$jar" ]; then
                    continue
                  fi
                  cp --archive "$jar" "$stateDir/plugins/"
                done
              ''
            else
              ''
                echo >&2 "warning: $stateDir starts with an empty state, while $(basename "$previous") has one"
                echo >&2 "warning: enable \`services.openfire.autoUpdateState\` to copy it over,"
                echo >&2 "warning: or migrate it by hand, see the upgrade guide."
              ''
          }
        fi

        mkdir -p \
          "$stateDir/conf" \
          "$stateDir/resources/security" \
          "$stateDir/plugins"
      ''
      # Only the jars that this script links are managed: the manifest of the previous start
      # says which ones to remove, with the directory the server extracted from each of them,
      # from which it would load a plugin even without the jar. The jars that the
      # administration console installed are left alone.
      + ''
        pluginsDir=$stateDir/plugins
        manifest=$stateDir/.declarative-plugins

        selected=
        for jar in ${cfg.package}/opt/plugins/*.jar${pluginJars}; do
          selected="$selected $(basename "$jar")"
        done

        if [ -e "$manifest" ]; then
          while read -r jar; do
            [ -n "$jar" ] || continue
            case " $selected " in
              *" $jar "*) continue ;;
            esac
            rm -f "$pluginsDir/$jar"
            rm -rf "$pluginsDir/''${jar%.jar}"
          done < "$manifest"
        fi

        : > "$manifest"
        for jar in ${cfg.package}/opt/plugins/*.jar${pluginJars}; do
          base=$(basename "$jar")
          ln -sf --no-dereference "$jar" "$pluginsDir/$base"
          printf '%s\n' "$base" >> "$manifest"
        done
      ''
      # Once the setup ran, the server replaces `autosetup` with `<setup>true</setup>`, and it
      # would run the setup again if the generated document brought `autosetup` back.
      + ''
        installConfiguration() {
          install --mode=600 "$OPENFIRE_DOCUMENT" "$stateConfig.new"
          replace-secret __admin-password__ \
            "$CREDENTIALS_DIRECTORY"/openfire.admin-password "$stateConfig.new"
          replace-secret __encryption-key__ \
            "$CREDENTIALS_DIRECTORY"/openfire.encryption-key "$stateConfig.new"
          if [ -e "$stateConfig" ] && grep -q "<setup>true</setup>" "$stateConfig"; then
            sed --in-place \
              --expression '/<autosetup>/,/<\/autosetup>/d' \
              --expression 's|</jive>|  <setup>true</setup>\n</jive>|' \
              "$stateConfig.new"
          fi
          mv "$stateConfig.new" "$stateConfig"
        }
      ''
      # The server resolves everything, including the files it writes, relative to one home,
      # so the read-only tree of the package is linked into the state directory instead of
      # being copied there.
      + ''
        for entry in bin lib; do
          ln -sf --no-dereference "$package/$entry" "$stateDir/$entry"
        done

        for entry in "$package"/conf/*; do
          case "$(basename "$entry")" in
            openfire.xml | security.xml) continue ;;
          esac
          ln -sf --no-dereference "$entry" "$stateDir/conf/$(basename "$entry")"
        done

        # The `admin` plugin is a directory of `opt/plugins` that the server reads in place.
        ln -sf --no-dereference \
          "$package/plugins/admin" \
          "$stateDir/plugins/admin"

        for entry in "$package"/resources/*; do
          if [ "$(basename "$entry")" = "security" ]; then
            continue
          fi
          ln -sf --no-dereference "$entry" "$stateDir/resources/$(basename "$entry")"
        done

        ln -sf --no-dereference \
          "$package/resources/security/java.security" \
          "$stateDir/resources/security/java.security"
      ''
      # The server opens these for writing, so they cannot be links into the store.
      + ''
        for file in \
          conf/security.xml \
          resources/security/keystore \
          resources/security/truststore \
          resources/security/client.truststore; do
          if [ -e "$stateDir/$file" ]; then
            continue
          fi
          install --mode=600 "$(readlink -f "$package/$file")" "$stateDir/$file"
        done
      ''
      # The missing configuration is what tells a first start.
      + ''
        if [ ! -e "$stateConfig" ]; then
          echo "Installing Openfire into $stateDir"
          installConfiguration
        fi
      ''
      # The configuration prevails over what the console saved, when it is asked to.
      + ''
        if [ "''${OVERWRITE_CONFIG:-0}" = 1 ]; then
          installConfiguration
          echo "Configuring Openfire from $stateConfig"
        fi
      '';
    };
  };
}
