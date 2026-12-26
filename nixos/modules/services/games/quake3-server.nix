{
  config,
  pkgs,
  lib,
  ...
}:

let
  inherit (lib)
    literalExpression
    literalMD
    mkEnableOption
    mkIf
    mkOption
    types
    ;
  cfg = config.services.quake3-server;

  toQuake3Value = value: if lib.isBool value then (if value then "1" else "0") else toString value;

  toQuake3Config =
    settings:
    lib.concatStrings (
      lib.mapAttrsToList (name: value: ''seta ${name} "${toQuake3Value value}"'' + "\n") settings
    );

  configFile = pkgs.writeText "q3ds-extra.cfg" ''
    ${toQuake3Config cfg.settings}
    ${cfg.extraConfig}
  '';

  baseq3InStore = builtins.typeOf cfg.baseq3 == "set";
  hasSecrets = cfg.secrets != { };
  runtimeHome = "/run/quake3-server";
  baseq3Source = if baseq3InStore then "${home}/.q3a/baseq3" else "${cfg.baseq3}/.q3a/baseq3";

  configScript = pkgs.writeShellScript "quake3-config" ''
    set -eu
    export PATH=${lib.makeBinPath [ pkgs.coreutils ]}:$PATH
    baseq3Dir="$RUNTIME_DIRECTORY/.q3a/baseq3"
    baseq3Source=${lib.escapeShellArg baseq3Source}
    mkdir -p "$baseq3Dir"
    for file in "$baseq3Source"/*.pk3; do
      ln -s "$file" "$baseq3Dir/"
    done
    install -m 600 ${configFile} "$baseq3Dir/nix.cfg"
    ${lib.concatStrings (
      lib.mapAttrsToList (name: _: ''
        printf 'seta %s "%s"\n' ${lib.escapeShellArg name} "$(cat "$CREDENTIALS_DIRECTORY"/${lib.escapeShellArg name})" >> "$baseq3Dir/nix.cfg"
      '') cfg.secrets
    )}
  '';

  home = pkgs.runCommand "quake3-home" { } ''
    mkdir -p $out/.q3a/baseq3

    for file in ${cfg.baseq3}/*; do
      ln -s $file $out/.q3a/baseq3/$(basename $file)
    done

    ln -s ${configFile} $out/.q3a/baseq3/nix.cfg
  '';
in
{

  imports = [
    (lib.mkRenamedOptionModule
      [ "services" "quake3-server" "port" ]
      [ "services" "quake3-server" "settings" "net_port" ]
    )
  ];

  options = {
    services.quake3-server = {
      enable = mkEnableOption "Quake 3 dedicated server";
      package = lib.mkPackageOption pkgs "ioquake3" { };

      openFirewall = mkOption {
        type = types.bool;
        default = false;
        description = ''
          Open the firewall.
        '';
      };

      settings = mkOption {
        type = types.submodule {
          freeformType = types.attrsOf (
            types.nullOr (
              types.oneOf [
                types.str
                types.bool
                types.int
                types.float
                types.port
              ]
            )
          );
          options = {
            net_port = lib.mkOption {
              type = lib.types.port;
              default = 27960;
              description = "UDP port for the dedicated server to bind to.";
            };
          };
        };
        default = { };
        example = {
          sv_hostname = "My Quake 3 server";
          g_gametype = 0;
          sv_pure = true;
        };
        description = ''
          Quake 3 cvars set via `seta` on server start (i.e. persisted,
          archive-flagged cvars – the vast majority of server settings).
          Note that options changed via RCON will not be persisted. To list
          all possible options, use "cvarlist 1" via RCON.

          For secret cvars such as `rconPassword` or `sv_privatePassword`, use
          {option}`services.quake3-server.secrets` instead.
        '';
      };

      secrets = mkOption {
        type = types.attrsOf types.externalPath;
        default = { };
        example = literalExpression ''
          {
            rconPassword = "/run/secrets/quake3-rcon-password";
            sv_privatePassword = "/run/secrets/quake3-private-password";
          }
        '';
        description = ''
          Quake 3 cvars whose values are read from secret files at service
          start. Each key is written as a `seta` cvar and its value is read
          from the given file using systemd's `LoadCredential`, so the secret
          never appears in the Nix store.

          Do not put secrets such as `rconPassword` or `sv_privatePassword`
          in {option}`services.quake3-server.settings` or
          {option}`services.quake3-server.extraConfig`.
        '';
      };

      extraConfig = mkOption {
        type = types.lines;
        default = "";
        example = ''
          // map rotation and other things that don't map onto plain cvars
          set d1 "map q3dm1 ; set nextmap vstr d2"
          set d2 "map q3dm7 ; set nextmap vstr d1"
          vstr d1

          // rarely needed: cvars with a non-seta flag
          sets sv_privatePassword "hidden"
        '';
        description = ''
          Extra configuration lines appended after `settings`, for anything
          that isn't a plain persisted cvar: map-rotation scripts, `exec`,
          `vstr`, aliases, or cvars that need `set`/`sets`/`sett`/`setu`
          instead of `seta`. Note that options changed via RCON will not be
          persisted. To list all possible options, use "cvarlist 1" via RCON.
        '';
      };

      baseq3 = mkOption {
        type = types.either types.package types.path;
        default = pkgs.symlinkJoin {
          name = "quake3-demo-content";
          paths = [
            pkgs.quake3demodata
            pkgs.quake3pointrelease
          ];
          # The demo packages store their files under `baseq3/`, while
          # packages passed to this option are expected to have the .pk3
          # files in the top-level directory.
          stripPrefix = "/baseq3";
        };
        defaultText = literalMD ''
          Freely redistributable Quake 3 demo data (`pak0`) plus the 1.32
          point release files (`pak1`-`pak8`), merged together.
        '';
        example = "/var/lib/q3ds";
        description = ''
          Path to the baseq3 files (pak*.pk3). If this is on the nix store
          (type = package) all .pk3 files should be saved in the top-level
          directory. If this is on another filesystem (e.g /var/lib/baseq3)
          the .pk3 files are searched in $baseq3/.q3a/baseq3/

          Defaults to the freely redistributable demo data (pak0) merged
          with the 1.32 point release files (pak1-pak8), so the game runs
          out of the box without owning a retail copy. This data has an
          unfree license, so unfree packages must be allowed (for example
          with `nixpkgs.config.allowUnfree = true`).

          To use a retail copy of Quake 3 instead, purchase a legitimate
          copy and change into the installation directory. You can either
          add all relevant files to the Nix store like this:

          ```sh
          mkdir /tmp/baseq3
          cp baseq3/pak*.pk3 /tmp/baseq3
          nix-store --add-fixed sha256 --recursive /tmp/baseq3
          ```

          and set this option to a path and copy the baseq3 directory into
          the .q3a subdirectory of that path.
        '';
      };
    };
  };

  config =
    let
      homeDirectory =
        if hasSecrets then
          runtimeHome
        else if baseq3InStore then
          home
        else
          cfg.baseq3;
    in
    mkIf cfg.enable {
      assertions = lib.mapAttrsToList (name: _: {
        assertion = !(builtins.hasAttr name cfg.settings);
        message = "services.quake3-server: `${name}` cannot be set in both `settings` and `secrets`.";
      }) cfg.secrets;

      networking.firewall.allowedUDPPorts = mkIf cfg.openFirewall [ cfg.settings.net_port ];

      systemd.services.q3ds = {
        description = "Quake 3 dedicated server";
        wantedBy = [ "multi-user.target" ];
        after = [ "network.target" ];

        environment.HOME = homeDirectory;

        serviceConfig = with lib; {
          Restart = "always";
          DynamicUser = true;
          WorkingDirectory = homeDirectory;
          RuntimeDirectory = mkIf hasSecrets "quake3-server";
          RuntimeDirectoryMode = mkIf hasSecrets "0700";
          LoadCredential = mkIf hasSecrets (mapAttrsToList (name: path: "${name}:${path}") cfg.secrets);

          # It is possible to alter configuration files via RCON. To ensure reproducibility we have to prevent this
          ReadOnlyPaths = if baseq3InStore then home else cfg.baseq3;
          ExecStartPre =
            if hasSecrets then
              "${configScript}"
            else
              optionalString (
                !baseq3InStore
              ) "+${pkgs.coreutils}/bin/cp ${configFile} ${cfg.baseq3}/.q3a/baseq3/nix.cfg";

          ExecStart = "${cfg.package}/bin/ioq3ded +exec nix.cfg";
        };
      };
    };
}
