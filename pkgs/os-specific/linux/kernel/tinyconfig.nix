{
  buildLinux,
  lib,
  linux,
}:

buildLinux {
  inherit (linux) src version;
  autoModules = false;
  kernelPreferBuiltin = true;
  # only use our `structuredExtraConfig`, don't inject stuff from `hostPlatform.linux-kernel.extraConfig`
  enableCommonConfig = false;
  defconfig = "tinyconfig";
  structuredExtraConfig = with lib.kernel; {
    MODULES = no;
  };
  ignoreConfigErrors = false;
}
