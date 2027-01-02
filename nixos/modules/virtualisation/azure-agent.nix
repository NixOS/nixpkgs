{ lib, ... }:

with lib;
warn
  ''
    `virtualisation.azure.agent` provided by `azure-agent.nix` module has been replaced
    by `services.walinuxagent` options, and will be removed in a future release.
  ''
  {

    imports = [
      (mkRenamedOptionModule
        [
          "virtualisation"
          "azure"
          "agent"
          "enable"
        ]
        [
          "services"
          "walinuxagent"
          "enable"
        ]
      )
      (mkRenamedOptionModule
        [
          "virtualisation"
          "azure"
          "agent"
          "verboseLogging"
        ]
        [
          "services"
          "walinuxagent"
          "settings"
          "Logs"
          "Verbose"
        ]
      )
      (mkRenamedOptionModule
        [
          "virtualisation"
          "azure"
          "agent"
          "mountResourceDisk"
        ]
        [
          "services"
          "walinuxagent"
          "settings"
          "ResourceDisk"
          "Format"
        ]
      )
    ];
  }
