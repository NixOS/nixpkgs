{
  config,
  pkgs,
  lib,
  ...
}:

let
  systemdCreds = "${config.boot.initrd.systemd.package}/bin/systemd-creds";
  credentialName = dest: "nixos-initrd-${lib.hashString "sha256" dest}";
  archivePath = dest: "/.initrd-secrets/${lib.removePrefix "/" dest}";
  targetPath = dest: "/${lib.removePrefix "/" dest}";

  decryptCredentials = lib.concatStringsSep "\n" (
    lib.mapAttrsToList (
      dest: _:
      let
        archive = archivePath dest;
        target = targetPath dest;
      in
      ''
        if [ -e ${lib.escapeShellArg archive} ]; then
          mkdir -p "$(dirname ${lib.escapeShellArg target})"
          ${lib.escapeShellArg systemdCreds} ${
            lib.escapeShellArgs (
              config.boot.initrd.credentials.decryptExtraArgs ++ [ "--name=${credentialName dest}" ]
            )
          } decrypt ${lib.escapeShellArg archive} ${lib.escapeShellArg target}
          chmod ${lib.escapeShellArg "--reference=${archive}"} ${lib.escapeShellArg target}
        fi
      ''
    ) config.boot.initrd.credentials.creds
  );
in
{
  config = lib.mkIf config.boot.initrd.enable {
    # Copy credentials into the initrd if they cannot be appended
    boot.initrd.systemd.contents = lib.mkIf (!config.boot.loader.supportsInitrdSecrets) (
      lib.mapAttrs' (
        dest: source:
        lib.nameValuePair (archivePath dest) {
          source = if source == null then dest else source;
        }
      ) config.boot.initrd.credentials.creds
    );
    # dlopened by systemd-creds, invisible to make-initrd-ng
    boot.initrd.systemd.storePaths = lib.optional (
      config.boot.initrd.credentials.creds != { }
    ) "${pkgs.openssl.out}/lib/libcrypto.so.3";

    # Copy credentials to their respective locations
    boot.initrd.systemd.services.initrd-nixos-copy-secrets =
      lib.mkIf (config.boot.initrd.credentials.creds != { })
        {
          description = "Copy secrets into place";
          # Run as early as possible
          wantedBy = [ "sysinit.target" ];
          before = [
            "cryptsetup-pre.target"
            "shutdown.target"
          ];
          conflicts = [ "shutdown.target" ];
          unitConfig.DefaultDependencies = false;

          # We write the credentials to /.initrd-secrets and move them because this allows
          # credentials to be written to /run. If we put the credential directly to /run and
          # drop this service, we'd mount the /run tmpfs over the credential, making it
          # invisible in stage 2.
          script =
            if config.boot.loader.supportsInitrdSecrets then
              ''
                export PATH=/bin:/sbin
                ${decryptCredentials}
              ''
            else
              ''
                export PATH=/bin:/sbin
                for secret in $(cd /.initrd-secrets; find . -type f -o -type l); do
                  mkdir -p "$(dirname "/$secret")"
                  cp "/.initrd-secrets/$secret" "/$secret"
                done
              '';

          serviceConfig = {
            Type = "oneshot";
            RemainAfterExit = true;
          };
        };
    # The script needs this
    boot.initrd.systemd.extraBin.find = "${pkgs.findutils}/bin/find";
  };
}
