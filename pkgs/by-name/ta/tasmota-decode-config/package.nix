{
  lib,
  fetchFromGitHub,
  python3,
  nix-update-script,
  versionCheckHook,
}:

python3.pkgs.buildPythonApplication (finalAttrs: {
  pname = "tasmota-decode-config";
  version = "16.1.0";

  src = fetchFromGitHub {
    owner = "tasmota";
    repo = "decode-config";
    tag = "v${finalAttrs.version}";
    hash = "sha256-PYt58ZS5lNwB8SE6RtxVxpK8HUP1dpGczM3TwL8e0dI=";
  };

  build-system = with python3.pkgs; [ setuptools ];

  dependencies = with python3.pkgs; [
    configargparse
    paho-mqtt
    requests
  ];

  pyproject = true;

  postInstall = ''
    mv $out/bin/{decode-config.py,tasmota-decode-config}
  '';

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Backup/restore and decode configuration tool for Tasmota";
    changelog = "https://github.com/tasmota/decode-config/releases/tag/${finalAttrs.src.tag}";
    homepage = "https://github.com/tasmota/decode-config";
    license = lib.licenses.lgpl3;
    mainProgram = "tasmota-decode-config";
    maintainers = with lib.maintainers; [ diogotcorreia ];
    platforms = lib.platforms.linux;
  };
})
