{
  config,
  lib,
  pkgs,
  utils,
  ...
}:
let
  cfg = config.services.fastrpc;

  rootDaemonUnits = {
    adsp = "adsprpcd";
    cdsp = "cdsprpcd";
    cdsp1 = "cdsp1rpcd";
    gdsp0 = "gdsp0rpcd";
    gdsp1 = "gdsp1rpcd";
    sdsp = "sdsprpcd";
  };
  archDomains = [
    "adsp"
    "cdsp"
    "mdsp"
    "sdsp"
  ];
  domainNames = lib.unique (lib.attrNames rootDaemonUnits ++ archDomains);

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

  model = "/sys/firmware/devicetree/base/model";
  machineConfig = (pkgs.formats.json { }).generate "fastrpc-machine.json" (
    {
      DSP_LIBRARY_PATH = "fastrpc/dsp";
    }
    // lib.concatMapAttrs (
      domain: { arch, ... }: lib.optionalAttrs (arch != null) { "${lib.toUpper domain}_ARCH" = arch; }
    ) (lib.getAttrs archDomains cfg.domains)
  );

  payloadDirs = lib.filterAttrs (_: dirs: dirs != [ ]) (
    lib.mapAttrs (_: domain: domain.payloadDirs) cfg.domains
  );
  dspLibraries = pkgs.runCommand "fastrpc-dsp-libraries" { } (
    lib.concatMapAttrsStringSep "" (domain: dirs: ''
      mkdir -p "$out/${domain}"
      ${lib.concatMapStrings (dir: ''
        cp -rsL --no-preserve=mode --update=none-fail "${dir}/." "$out/${domain}/"
      '') dirs}
    '') payloadDirs
  );

  listenerServices =
    lib.mapAttrs' (domain: unit: lib.nameValuePair unit { wantedBy = deviceUnits domain; }) (
      lib.filterAttrs (domain: _: cfg.domains.${domain}.listeners.root.enable) rootDaemonUnits
    )
    // lib.optionalAttrs cfg.domains.adsp.listeners.audioPd.enable {
      adsprpcd_audiopd.wantedBy = deviceUnits "adsp";
    }
    // lib.optionalAttrs cfg.domains.adsp.listeners.sensorsPd.enable {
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

    domains = lib.genAttrs domainNames (
      domain:
      {
        payloadDirs = lib.mkOption {
          type = lib.types.listOf lib.types.path;
          default = [ ];
          apply = lib.unique;
          example = lib.literalExpression ''
            [ "''${socPackage}/QualcommBSP/NPU/qcnspmcdm8480/CDSP" ]
          '';
          description = ''
            Directories containing FastRPC shells and DSP libraries for this
            domain. Multiple directories are merged, with duplicate file paths
            rejected. Paths inside Nix package outputs keep the payloads in the
            system closure.
          '';
        };
      }
      // lib.optionalAttrs (lib.elem domain archDomains) {
        arch = lib.mkOption {
          # FastRPC stores the prefix, hex digits and terminating NUL in eight bytes.
          type = lib.types.nullOr (lib.types.strMatching "v[0-9a-f]{1,6}");
          default = null;
          example = if domain == "cdsp" then "v81" else "v60";
          description = ''
            Fallback Hexagon architecture for ${lib.toUpper domain} when the kernel
            cannot report `ARCH_VER`. Leave unset to omit `${lib.toUpper domain}_ARCH`
            from the machine configuration.
          '';
        };
      }
      // lib.optionalAttrs (rootDaemonUnits ? ${domain}) {
        listeners = {
          root.enable = lib.mkEnableOption "the FastRPC ${domain} root/static-PD listener";
        }
        // lib.optionalAttrs (domain == "adsp") {
          audioPd.enable = lib.mkEnableOption ''
            the ADSP Audio PD listener. Enable only with the required DSP payload,
            audio modules, and reserved FastRPC remote heap
          '';

          sensorsPd.enable = lib.mkEnableOption ''
            the ADSP Sensors PD listener. Enable only after installing and
            initializing the board's sensor configuration and registry
          '';
        };
      }
    );
  };

  config = lib.mkIf cfg.enable {
    assertions = [
      {
        assertion = config.hardware.deviceTree.enable;
        message = "FastRPC requires hardware.deviceTree.enable = true.";
      }
      {
        assertion = payloadDirs != { };
        message = ''
          At least one services.fastrpc.domains.<domain>.payloadDirs entry
          must be nonempty when FastRPC is enabled.
        '';
      }
    ];

    users.groups.fastrpc = { };
    services.udev.packages = [ udevRules ];
    systemd.packages = [ cfg.package ];
    environment.systemPackages = [ cfg.package ];

    environment.etc = {
      # FastRPC only reads regular files in conf.d, so link the directory.
      "qcom/conf.d".source = "/run/fastrpc";
      "qcom/fastrpc/dsp".source = dspLibraries;
    };

    systemd.services = listenerServices // {
      fastrpc-config = {
        description = "FastRPC machine configuration";
        wantedBy = [ "sysinit.target" ];
        requiredBy = [ "sysinit-reactivation.target" ];
        before = [
          "sysinit.target"
          "sysinit-reactivation.target"
          "shutdown.target"
        ];
        conflicts = [ "shutdown.target" ];
        unitConfig = {
          DefaultDependencies = false;
          ConditionPathExists = model;
        };
        serviceConfig = {
          Type = "oneshot";
          RemainAfterExit = true;
          RuntimeDirectory = "fastrpc";
        };
        # FastRPC looks up its settings by the running device tree's model.
        # JSON is valid YAML.
        script = ''
          ${lib.getExe pkgs.jq} --rawfile model ${model} \
            '{ machines: { ($model | rtrimstr("\u0000")): . } }' \
            ${machineConfig} > /run/fastrpc/fastrpc.yaml
        '';
      };
    };
  };
}
