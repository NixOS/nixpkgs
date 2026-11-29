{ config, lib, ... }:
{
  imports = [ ./proxmox-image.nix ];

  proxmox.partitionTableType = "hybrid";
  proxmox.filenameSuffix = lib.mkDefault "${config.proxmox.qemuConf.name}-hybrid";

  meta.maintainers = [ lib.maintainers.illustris ];
}
