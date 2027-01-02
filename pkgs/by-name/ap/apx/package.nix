{
  lib,
  stdenv,
  buildGoModule,
  fetchFromGitHub,
  installShellFiles,
  distrobox,
  podman,
  writableTmpDirAsHomeHook,
  curl,
  jq,
  common-updater-scripts,
  nix-update,
  writeShellScript,
}:

buildGoModule (finalAttrs: {
  pname = "apx";
  version = "3.1.2";
  versionConfig = "1.1.1";

  src = fetchFromGitHub {
    owner = "Vanilla-OS";
    repo = "apx";
    tag = "v${finalAttrs.version}";
    hash = "sha256-srui4a3ua/izjFXJGnxlp9GkDF8ttyY6T9juXvrLd5A=";
  };

  # Official Vanilla APX configs (stacks + package-managers)
  configsSrc = fetchFromGitHub {
    owner = "Vanilla-OS";
    repo = "vanilla-apx-configs";
    tag = "v${finalAttrs.versionConfig}";
    hash = "sha256-rn4RiaaXlT/07PZLAgY9Y1T2HlG/D/zK8jsxNOE8Du8=";
  };

  vendorHash = "sha256-rxJmlxEzWvLtkuEDFqpKSgqHY+5pZxQSFdngk4uT8qY=";

  subPackages = [ "cmd" ];

  # podman needed for apx to not error when building shell completions
  nativeBuildInputs = [
    installShellFiles
    writableTmpDirAsHomeHook
  ]
  ++ lib.optionals (stdenv.buildPlatform.canExecute stdenv.hostPlatform) [
    podman
  ];

  ldflags = [
    "-s"
    "-w"
    "-X main.Version=v${finalAttrs.version}"
  ];

  postPatch = ''
    substituteInPlace config/apx.json \
      --replace-fail "/usr/share/apx/distrobox/distrobox" "${distrobox}/bin/distrobox" \
      --replace-fail "/usr/share/apx" "$out/share/apx"
  '';

  # APX 3 uses the Vanilla OS SDK to find config.json.
  # Change only the system data path, preserving user and /etc overrides.
  postConfigure = ''
    chmod u+w vendor/github.com/vanilla-os/sdk/pkg/v1/conf
    chmod u+w vendor/github.com/vanilla-os/sdk/pkg/v1/conf/conf.go
    substituteInPlace vendor/github.com/vanilla-os/sdk/pkg/v1/conf/conf.go \
      --replace-fail 'filepath.Join(b.prefix, "/usr/share", b.domain)' \
        "filepath.Join(b.prefix, \"$out/share\", b.domain)"
  '';

  postInstall = ''
    mv "$out/bin/cmd" "$out/bin/apx"

    install -Dm444 config/apx.json "$out/share/apx/config.json"
    cp -r ${finalAttrs.configsSrc}/stacks "$out/share/apx/"
    cp -r ${finalAttrs.configsSrc}/package-managers "$out/share/apx/"

    installManPage man/man1/*
    install -Dm444 README.md -t "$out/share/doc/apx"
    install -Dm444 COPYING.md "$out/share/licenses/apx/LICENSE"
  ''
  + lib.optionalString (stdenv.buildPlatform.canExecute stdenv.hostPlatform) ''
    export XDG_DATA_HOME="$TMPDIR/apx-data"
    export XDG_CONFIG_HOME="$TMPDIR/apx-config"

    "$out/bin/apx" --completion bash > apx.bash
    "$out/bin/apx" --completion fish > apx.fish
    "$out/bin/apx" --completion zsh > apx.zsh

    installShellCompletion --cmd apx \
      --bash apx.bash \
      --fish apx.fish \
      --zsh apx.zsh
  '';

  passthru.updateScript = writeShellScript "update-apx" ''
    set -euo pipefail

    export PATH=${
      lib.makeBinPath [
        curl
        jq
        common-updater-scripts
        nix-update
      ]
    }:$PATH

    latestConfig=$(curl -fsSL \
      https://api.github.com/repos/Vanilla-OS/vanilla-apx-configs/releases/latest \
      | jq -er '.tag_name | select(type == "string" and startswith("v")) | ltrimstr("v")')

    update-source-version apx "$latestConfig" \
      --version-key=versionConfig \
      --source-key=configsSrc

    nix-update apx
  '';

  __structuredAttrs = true;

  meta = {
    description = "Vanilla OS package manager";
    longDescription = ''
      Apx is the Vanilla OS package manager that allows you to install packages
      from multiple sources inside managed containers without altering the host system.

      Apx requires a container engine. To use it with Podman on NixOS,
      add the following to your configuration.nix:

        virtualisation.podman.enable = true;
        environment.systemPackages = with pkgs; [ apx ];
    '';
    homepage = "https://github.com/Vanilla-OS/apx";
    changelog = "https://github.com/Vanilla-OS/apx/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.gpl3Only;
    maintainers = with lib.maintainers; [ masrlinu ];
    mainProgram = "apx";
  };
})
