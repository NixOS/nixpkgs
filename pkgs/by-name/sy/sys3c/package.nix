{
  lib,
  stdenv,
  fetchFromGitHub,
  asciidoctor,
  meson,
  ninja,
  versionCheckHook,
  nix-update-script,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "sys3c";
  version = "0.5.0";

  __structuredAttrs = true;
  strictDeps = true;

  src = fetchFromGitHub {
    owner = "kichikuou";
    repo = "sys3c";
    tag = "v${finalAttrs.version}";
    hash = "sha256-usW2TUMnu8G0gt8jppj6QwSYrQwxPVCswxmEdHsiH3c=";
  };

  nativeBuildInputs = [
    asciidoctor
    meson
    ninja
  ];

  doCheck = stdenv.buildPlatform.canExecute stdenv.hostPlatform;

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Compiler and decompiler for AliceSoft's System 1-3 game engines";
    homepage = "https://github.com/kichikuou/sys3c";
    changelog = "https://github.com/kichikuou/sys3c/blob/${finalAttrs.src.tag}/CHANGELOG.md";
    license = lib.licenses.gpl2Plus;
    maintainers = with lib.maintainers; [ iedame ];
    mainProgram = "sys3c";
    platforms = lib.platforms.unix;
  };
})
