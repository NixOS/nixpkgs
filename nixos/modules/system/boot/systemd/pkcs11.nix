{
  config,
  lib,
  pkgs,
  utils,
  ...
}:
let
  cfg = config.boot.initrd.systemd.pkcs11;
  systemd = config.boot.initrd.systemd.package;
  openscModule = "${pkgs.opensc}/lib/opensc-pkcs11.so";

  # Only configure cryptsetup services that use PKCS#11.
  pkcs11Devices = lib.filterAttrs (
    _: device: lib.any (lib.hasPrefix "pkcs11-uri=") device.crypttabExtraOpts
  ) config.boot.initrd.luks.devices;

  cryptsetupServices = lib.mapAttrs' (
    name: _:
    lib.nameValuePair "systemd-cryptsetup@${utils.escapeSystemdPath name}" {
      overrideStrategy = "asDropin";

      # Use Wants rather than Requires to avoid coupling the lifetime
      # of encrypted mappings to that of the PC/SC socket.
      #
      # The socket is stopped during initrd cleanup. A Requires
      # dependency would propagate the stop operation to cryptsetup
      # services, prematurely detaching their encrypted mappings.
      #
      # A weak dependency also allows password-based unlocking if
      # the PC/SC infrastructure fails to start.
      wants = [ "pcscd.socket" ];
      after = [ "pcscd.socket" ];

      environment = lib.optionalAttrs cfg.debug {
        P11_KIT_DEBUG = "all";
      };
    }
  ) pkcs11Devices;
in
{
  options.boot.initrd.systemd.pkcs11 = {
    enable = lib.mkEnableOption ''
      OpenSC-backed PKCS#11 support for unlocking LUKS devices in the
      systemd initrd. This also enables {option}`boot.initrd.systemd.pcscd.enable`.

      Enroll the token on each LUKS2 device with {manpage}`systemd-cryptenroll(1)`
      and add `pkcs11-uri=auto` to
      {option}`boot.initrd.luks.devices.<name>.crypttabExtraOpts` for that device.
      See {manpage}`crypttab(5)` for other `pkcs11-uri=` values'';

    debug = lib.mkEnableOption "PKCS#11 diagnostic utilities and verbose p11-kit logging in the initrd";
  };

  config = lib.mkIf cfg.enable {
    boot.initrd.systemd = {
      pcscd.enable = true;

      storePaths = [
        "${systemd}/lib/cryptsetup/libcryptsetup-token-systemd-pkcs11.so"
        openscModule
        "${lib.getLib pkgs.p11-kit}/lib/libp11-kit.so.0"
      ]
      ++ lib.optionals cfg.debug [
        "${lib.getBin pkgs.p11-kit}/bin/p11-kit"
        "${lib.getBin pkgs.opensc}/bin/opensc-tool"
      ];

      contents."/etc/pkcs11/modules/opensc.module".text = ''
        module: ${openscModule}
      '';

      services = cryptsetupServices;
    };
  };

  meta.maintainers = [ lib.maintainers.jraygauthier ];
}
