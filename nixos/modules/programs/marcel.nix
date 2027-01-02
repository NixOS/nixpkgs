{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.programs.marcel;

  integratedPackage = pkgs.symlinkJoin {
    name = "marcel-integrated-${lib.getVersion cfg.package}";
    paths = [ cfg.package ];
    nativeBuildInputs = [ pkgs.makeWrapper ];
    inherit (cfg.package) meta;

    postBuild = ''
      wrapProgram "$out/bin/marcel-rs" ${
        lib.escapeShellArgs (
          lib.optionals cfg.fileManager1 [
            "--set"
            "MARCEL_CLAIM_FILE_MANAGER1"
            "1"
          ]
          ++ lib.optionals cfg.fileChooserPortal [
            "--set"
            "MARCEL_CLAIM_FILE_CHOOSER"
            "1"
          ]
        )
      }

      service="$out/share/dbus-1/services/io.github.berker_z.Marcel.service"
      cp --remove-destination "$(readlink -f "$service")" "$service"
      substituteInPlace "$service" \
        --replace-fail "${cfg.package}/bin/marcel-rs" "$out/bin/marcel-rs"

      installService() {
        local name="$1"
        install -Dm644 "${cfg.package}/share/marcel/$name.service" \
          "$out/share/dbus-1/services/$name.service"
        substituteInPlace "$out/share/dbus-1/services/$name.service" --replace-fail @marcel@ "$out"
      }

      ${lib.optionalString cfg.fileManager1 ''
        installService org.freedesktop.FileManager1
      ''}

      ${lib.optionalString cfg.fileChooserPortal ''
        installService org.freedesktop.impl.portal.desktop.marcel
        install -Dm644 "${cfg.package}/share/marcel/marcel.portal" \
          "$out/share/xdg-desktop-portal/portals/marcel.portal"
      ''}
    '';
  };

  package =
    if cfg.fileManager1 then
      lib.hiPrio integratedPackage
    else if cfg.fileChooserPortal then
      integratedPackage
    else
      cfg.package;
in
{
  options.programs.marcel = {
    enable = lib.mkEnableOption "the Marcel file manager";

    package = lib.mkPackageOption pkgs "marcel-rs" { };

    defaultDirectoryHandler = lib.mkEnableOption "Marcel as the default application for opening folders";

    fileManager1 = lib.mkEnableOption ''
      Marcel as the system's session D-Bus service for
      `org.freedesktop.FileManager1` actions such as “Show in Folder”
    '';

    fileChooserPortal = lib.mkEnableOption "Marcel's XDG FileChooser backend" // {
      description = ''
        Register Marcel as an XDG FileChooser backend. Select it by setting
        `xdg.portal.config.<desktop>."org.freedesktop.impl.portal.FileChooser"`
        to `[ "marcel" ]` alongside the desktop's other portal preferences.
        Use `common` for a desktop that uses the generic portal configuration.
      '';
    };
  };

  config = lib.mkIf cfg.enable (
    lib.mkMerge [
      {
        environment.systemPackages = [ package ];
      }

      (lib.mkIf cfg.defaultDirectoryHandler {
        xdg.mime.enable = lib.mkDefault true;
        xdg.mime.defaultApplications."inode/directory" = lib.mkDefault "io.github.berker_z.Marcel.desktop";
      })

      (lib.mkIf cfg.fileManager1 {
        services.dbus.packages = lib.mkBefore [ package ];
      })

      (lib.mkIf cfg.fileChooserPortal {
        xdg.portal = {
          enable = lib.mkDefault true;
          extraPortals = [ package ];
        };
      })
    ]
  );

  meta = {
    maintainers = [ lib.maintainers.berker-z ];
    doc = ./marcel.md;
  };
}
