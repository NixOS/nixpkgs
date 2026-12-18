# SPDX-FileCopyrightText: 2026 dmfrpro
# SPDX-License-Identifier: MIT
# Adapted from https://github.com/dmfrpro/glymur-hardware/blob/5f653115a6431af0ad6fe34da5dd8604ab7219c8/modules/fastrpc.nix

{
  config,
  lib,
  pkgs,
  utils,
  ...
}:
let
  cfg = config.services.fastrpc;
  dt = config.hardware.deviceTree;

  rootDaemonUnits = {
    adsp = "adsprpcd";
    cdsp = "cdsprpcd";
    cdsp1 = "cdsp1rpcd";
    gdsp0 = "gdsp0rpcd";
    gdsp1 = "gdsp1rpcd";
    sdsp = "sdsprpcd";
  };

  daemonDevices = domain: [
    "/dev/fastrpc-${domain}"
    "/dev/fastrpc-${domain}-secure"
  ];
  deviceUnits =
    domain: map (device: "${utils.escapeSystemdPath device}.device") (daemonDevices domain);

  # Keep upstream permissions and device tags, but let wantedBy select listeners.
  udevRules = pkgs.runCommand "fastrpc-udev-rules" { } ''
    mkdir -p "$out/lib/udev/rules.d"
    rules="$out/lib/udev/rules.d/60-fastrpc.rules"
    sed -E '/^#/d; s/, (PROGRAM==|ENV\{SYSTEMD_WANTS\}).*$//' \
      ${cfg.package}/lib/udev/rules.d/60-fastrpc.rules > "$rules"
    if grep -F SYSTEMD_WANTS "$rules"; then
      echo "Unexpected FastRPC listener activation rule" >&2
      exit 1
    fi
  '';

  yamlFor =
    model:
    ''
      machines:
        ${model}:
          DSP_LIBRARY_PATH: fastrpc/dsp
    ''
    + lib.concatMapAttrsStringSep "" (
      domain: arch: lib.optionalString (arch != null) "    ${lib.toUpper domain}_ARCH: ${arch}\n"
    ) cfg.dspArch;

  configurationFile =
    if cfg.machineName != null then
      pkgs.writeText "fastrpc.yaml" (yamlFor (builtins.toJSON cfg.machineName))
    else if dt.enable && dt.name != null && dt.package != null then
      pkgs.runCommand "fastrpc.yaml"
        {
          nativeBuildInputs = [
            pkgs.buildPackages.dtc
            pkgs.buildPackages.jq
          ];
        }
        ''
          model="$(fdtget ${lib.escapeShellArg "${dt.package}/${dt.name}"} / model)"
          test -n "$model"
          quoted="$(printf %s "$model" | jq -Rs .)"
          cat > "$out" <<EOF
          ${lib.trim (yamlFor "$quoted")}
          EOF
        ''
    else
      null;

  dspLibraries =
    if cfg.extraDspPackages == { } then
      "${cfg.boardPackage}/lib/dsp"
    else
      pkgs.runCommand "fastrpc-dsp-libraries" { } (
        ''
          cp -rsL --no-preserve=mode ${cfg.boardPackage}/lib/dsp "$out"
        ''
        + lib.concatMapAttrsStringSep "" (
          domain: packages:
          lib.concatMapStrings (package: ''
            mkdir -p "$out/${domain}"
            cp -rsL --no-preserve=mode --update=none-fail \
              "${package}/lib/dsp/${domain}/." "$out/${domain}/"
          '') packages
        ) cfg.extraDspPackages
      );

  rootServices = lib.listToAttrs (
    map (domain: {
      name = rootDaemonUnits.${domain};
      value.wantedBy = deviceUnits domain;
    }) cfg.rootDaemons
  );
in
{
  meta = {
    doc = ./fastrpc.md;
    maintainers = with lib.maintainers; [
      birkskyum
      dmfrpro
    ];
  };

  options.services.fastrpc = {
    enable = lib.mkEnableOption "Qualcomm FastRPC userspace";

    package = lib.mkPackageOption pkgs "fastrpc" { };

    boardPackage = lib.mkOption {
      type = lib.types.nullOr lib.types.package;
      default = null;
      example = lib.literalExpression "pkgs.callPackage ./board-dsp.nix { }";
      description = ''
        Package containing the board's firmware-matched DSP shells and libraries
        under `lib/dsp`, with one subdirectory per DSP domain.
        Required when FastRPC is enabled.
      '';
    };

    extraDspPackages = lib.mkOption {
      type = lib.types.addCheck (lib.types.attrsOf (lib.types.listOf lib.types.package)) (
        packages: lib.all (domain: builtins.match "[a-z][a-z0-9]*" domain != null) (lib.attrNames packages)
      );
      default = { };
      apply = lib.mapAttrs (_: lib.unique);
      example = lib.literalExpression ''
        { cdsp = [ (pkgs.callPackage ./video-dsp.nix { }) ]; }
      '';
      description = ''
        Additional DSP libraries by domain. Each package provides its libraries
        under `lib/dsp/<domain>`. Files must have unique names within a domain.
      '';
    };

    machineName = lib.mkOption {
      type = lib.types.nullOr lib.types.nonEmptyStr;
      default = null;
      example = "ASUS Zenbook A16 (UX3607OA)";
      description = ''
        Exact device tree model used for the FastRPC machine entry. By default,
        the model is read from the device tree selected by
        {option}`hardware.deviceTree.name`.
      '';
    };

    dspArch = lib.genAttrs [ "adsp" "cdsp" "mdsp" "sdsp" ] (
      domain:
      lib.mkOption {
        # FastRPC stores the prefix, hex digits and terminating NUL in eight bytes.
        type = lib.types.nullOr (lib.types.strMatching "v[0-9a-f]{1,6}");
        default = null;
        example = if domain == "cdsp" then "v81" else "v60";
        description = ''
          Fallback Hexagon architecture for ${lib.toUpper domain} when the kernel
          cannot report `ARCH_VER`. Leave unset to omit `${lib.toUpper domain}_ARCH`
          from the machine configuration.
        '';
      }
    );

    rootDaemons = lib.mkOption {
      type = lib.types.listOf (lib.types.enum (lib.attrNames rootDaemonUnits));
      default = [ ];
      apply = lib.unique;
      example = [ "cdsp" ];
      description = ''
        DSP domains whose root process domain listeners should start when
        their device nodes appear. Dynamic user process domains do not require
        these listeners.
      '';
    };

    audioPd.enable = lib.mkEnableOption ''
      the ADSP Audio PD listener. Enable only with the required DSP payload,
      audio modules, and reserved FastRPC remote heap
    '';

    sensorsPd.enable = lib.mkEnableOption ''
      the ADSP Sensors PD listener. Enable only after installing and
      initializing the board's sensor configuration and registry
    '';
  };

  config = lib.mkIf cfg.enable {
    assertions = [
      {
        assertion = cfg.boardPackage != null;
        message = "services.fastrpc.boardPackage must be set when FastRPC is enabled.";
      }
      {
        assertion = configurationFile != null;
        message = ''
          FastRPC requires services.fastrpc.machineName or an explicit
          hardware.deviceTree.name with hardware.deviceTree.enable.
        '';
      }
    ];

    users.groups.fastrpc = { };
    services.udev.packages = [ udevRules ];
    systemd.packages = [ cfg.package ];
    environment.systemPackages = [ cfg.package ];

    environment.etc = {
      "qcom/conf.d/fastrpc.yaml" = lib.mkIf (configurationFile != null) {
        source = configurationFile;
        # FastRPC only reads regular files (DT_REG) in conf.d.
        mode = "0444";
      };
      "qcom/fastrpc/dsp" = lib.mkIf (cfg.boardPackage != null) {
        source = dspLibraries;
      };
    };

    systemd.services =
      rootServices
      // lib.optionalAttrs cfg.audioPd.enable {
        adsprpcd_audiopd.wantedBy = deviceUnits "adsp";
      }
      // lib.optionalAttrs cfg.sensorsPd.enable {
        adsprpcd_sensorspd = {
          description = "FastRPC ADSP Sensors PD listener";
          wantedBy = deviceUnits "adsp";
          after = deviceUnits "adsp";
          unitConfig.ConditionPathExists = map (device: "|${device}") (daemonDevices "adsp");
          serviceConfig = {
            Type = "exec";
            ExecStart = "${lib.getExe' cfg.package "adsprpcd"} sensorspd adsp";
            Restart = "on-failure";
            RestartSec = 5;
            RestartForceExitStatus = "SIGTERM";
            RestartPreventExitStatus = "2 32";
          };
        };
      };
  };
}
