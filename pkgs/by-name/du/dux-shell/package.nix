{
  lib,
  buildGo127Module,
  dux-qt-runtime,
  fetchFromGitHub,
  installShellFiles,
  makeWrapper,
  nix-update-script,
  coreutils,
  fprintd,
  kdePackages,
  pam,
  pam_u2f,
}:

buildGo127Module (
  finalAttrs:
  let
    qmlPkgs = with kdePackages; [
      kirigami.unwrapped
      sonnet
      qtmultimedia
      qtimageformats
      kimageformats
    ];
  in
  {
    pname = "dux-shell";
    version = "2.2.0";

    __structuredAttrs = true;

    src = fetchFromGitHub {
      owner = "duxlabs-dev";
      repo = "dux-shell";
      tag = "v${finalAttrs.version}";
      fetchSubmodules = true;
      hash = "sha256-BsjBcfCaOA/ZwMw+vqGbyQ5ejFAu2UbThTT0bn5bfw0=";
    };

    sourceRoot = "${finalAttrs.src.name}/core";

    vendorHash = "sha256-WM2wo9z7JiOncoXfR3oixndoRwc1Iu6DrjrIx1iymBY=";

    tags = [ "withshell" ];

    ldflags = [
      "-s"
      "-w"
      "-X main.Version=${finalAttrs.version}"
    ];

    subPackages = [ "cmd/dms" ];

    nativeBuildInputs = [
      installShellFiles
      makeWrapper
    ];

    preBuild = ''
      chmod -R u+w ../quickshell

      substituteInPlace ../quickshell/assets/pam/fprint \
        --replace-fail pam_fprintd.so ${fprintd}/lib/security/pam_fprintd.so \
        --replace-fail pam_deny.so ${pam}/lib/security/pam_deny.so \
        --replace-fail pam_permit.so ${pam}/lib/security/pam_permit.so

      substituteInPlace ../quickshell/assets/pam/u2f \
        --replace-fail pam_u2f.so ${pam_u2f}/lib/security/pam_u2f.so \
        --replace-fail pam_deny.so ${pam}/lib/security/pam_deny.so \
        --replace-fail pam_permit.so ${pam}/lib/security/pam_permit.so

      substituteInPlace ../quickshell/assets/pam/other \
        --replace-fail pam_deny.so ${pam}/lib/security/pam_deny.so

      make QTRUNTIME=0 sync-shell
    '';

    postInstall = ''
      install -D ${finalAttrs.src}/assets/dms-open.desktop \
        $out/share/applications/dms-open.desktop
      install -D ${finalAttrs.src}/assets/dev.duxlabs.shell.desktop \
        $out/share/applications/dev.duxlabs.shell.desktop
      install -D ${finalAttrs.src}/assets/dev.duxlabs.shell.notepad.desktop \
        $out/share/applications/dev.duxlabs.shell.notepad.desktop
      install -D ${finalAttrs.src}/assets/dev.duxlabs.shell.svg \
        $out/share/icons/hicolor/scalable/apps/dev.duxlabs.shell.svg

      # Restore the original Qt paths when DMS launches other applications.
      ${dux-qt-runtime.wrapDuxApp {
        program = "dms";
        extraQtPackages = qmlPkgs;
        extraArgs = ''
          --run 'export DMS_ORIG_NIXPKGS_QT6_QML_IMPORT_PATH="''${NIXPKGS_QT6_QML_IMPORT_PATH:-}"' \
          --run 'export DMS_ORIG_QT_PLUGIN_PATH="''${QT_PLUGIN_PATH:-}"'
        '';
      }}

      install -Dm644 ${finalAttrs.src}/assets/systemd/dms.service \
        $out/lib/systemd/user/dms.service

      substituteInPlace $out/lib/systemd/user/dms.service \
        --replace-fail /usr/bin/dms $out/bin/dms \
        --replace-fail /bin/kill ${coreutils}/bin/kill

      installShellCompletion --cmd dms \
        --bash <($out/bin/dms completion bash) \
        --fish <($out/bin/dms completion fish) \
        --zsh <($out/bin/dms completion zsh)
    '';

    passthru = {
      updateScript = nix-update-script { };
    };

    meta = {
      description = "Desktop shell for Wayland compositors built with Qt Quick and Go";
      homepage = "https://duxlabs.dev";
      changelog = "https://github.com/duxlabs-dev/dux-shell/releases/tag/v${finalAttrs.version}";
      license = lib.licenses.mit;
      teams = [ lib.teams.duxlabs ];
      mainProgram = "dms";
      platforms = lib.platforms.linux;
    };
  }
)
