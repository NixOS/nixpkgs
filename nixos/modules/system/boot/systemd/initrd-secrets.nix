{
  config,
  pkgs,
  lib,
  ...
}:

let
  credentialName = dest: "nixos-initrd-${lib.hashString "sha256" dest}";
  archivePath = dest: "/.initrd-secrets/${lib.removePrefix "/" dest}";
  targetPath = dest: "/${lib.removePrefix "/" dest}";
in
{
  config = lib.mkIf config.boot.initrd.enable {
    # Copy credentials into the initrd if they cannot be appended
    boot.initrd.systemd.contents = lib.mkIf (!config.boot.loader.supportsInitrdSecrets) (
      if (config.boot.initrd.credentials.creds != { }) then
        (lib.mapAttrs' (
          dest: source:
          lib.nameValuePair (archivePath dest) {
            source = if source == null then dest else source;
          }
        ) config.boot.initrd.credentials.creds)
      else
        (lib.mapAttrs' (
          dest: source:
          lib.nameValuePair "/.initrd-secrets/${dest}" { source = if source == null then dest else source; }
        ) config.boot.initrd.secrets)
    );

    # dlopened by systemd-creds, invisible to make-initrd-ng
    boot.initrd.systemd.storePaths = lib.optional (
      config.boot.initrd.credentials.creds != { }
    ) "${pkgs.openssl.out}/lib/libcrypto.so";

    # Copy credentials to their respective locations
    boot.initrd.systemd.services.initrd-nixos-copy-secrets =
      lib.mkIf ((config.boot.initrd.secrets != { }) || (config.boot.initrd.credentials.creds != { }))
        {
          description = "Copy secrets into place";
          # Run as early as possible
          wantedBy = [ "sysinit.target" ];
          before = [
            "cryptsetup-pre.target"
            "shutdown.target"
          ];
          after =
            lib.optionals (config.boot.initrd.credentials.key != null && config.boot.initrd.systemd.tpm2.enable)
              [
                "systemd-modules-load.service"
                "tpm2.target"
              ];
          conflicts = [ "shutdown.target" ];
          unitConfig.DefaultDependencies = false;
          path =
            lib.optionals
              (config.boot.loader.supportsInitrdSecrets && (config.boot.initrd.credentials.creds != { }))
              [
                config.boot.initrd.systemd.package
                pkgs.coreutils
              ];

          # We write the credentials to /.initrd-secrets and move them because this allows
          # credentials to be written to /run. If we put the credential directly to /run and
          # drop this service, we'd mount the /run tmpfs over the credential, making it
          # invisible in stage 2.
          script =
            if (config.boot.loader.supportsInitrdSecrets && config.boot.initrd.credentials.creds != { }) then
              lib.concatStringsSep "\n" (
                lib.mapAttrsToList (
                  dest: _:
                  let
                    archive = archivePath dest;
                    target = targetPath dest;
                  in
                  # bash
                  ''
                    mkdir -p "$(dirname ${lib.escapeShellArg target})"
                    systemd-creds ${
                      lib.escapeShellArgs (
                        lib.unique (
                          (lib.optionals (config.boot.initrd.credentials.key == null) [ "--allow-null" ])
                          ++ config.boot.initrd.credentials.decryptExtraArgs
                        )
                        ++ [ "--name=${credentialName dest}" ]
                      )
                    } decrypt ${lib.escapeShellArg archive} ${lib.escapeShellArg target}
                    chmod ${lib.escapeShellArg "--reference=${archive}"} ${lib.escapeShellArg target}
                  ''
                ) config.boot.initrd.credentials.creds
              )
            else
              # bash
              ''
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
