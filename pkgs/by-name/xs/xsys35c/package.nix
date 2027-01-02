{
  lib,
  stdenv,
  fetchFromGitHub,
  asciidoctor,
  meson,
  ninja,
  pkg-config,
  libpng,
  zlib,
  versionCheckHook,
  nix-update-script,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "xsys35c";
  version = "1.14.0";

  __structuredAttrs = true;
  strictDeps = true;

  src = fetchFromGitHub {
    owner = "kichikuou";
    repo = "xsys35c";
    tag = "v${finalAttrs.version}";
    hash = "sha256-zOG/YO8Yq6u2AnKw2I3imFRlFv+3Hbo6WnUl6fjzfoU=";
  };

  nativeBuildInputs = [
    asciidoctor
    meson
    ninja
    pkg-config
  ];

  buildInputs = [
    libpng
    zlib
  ];

  doCheck = stdenv.buildPlatform.canExecute stdenv.hostPlatform;

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Compiler and decompiler for AliceSoft's System 3.x game engine";
    homepage = "https://github.com/kichikuou/xsys35c";
    changelog = "https://github.com/kichikuou/xsys35c/blob/${finalAttrs.src.tag}/CHANGELOG.md";
    license = lib.licenses.gpl2Plus;
    maintainers = with lib.maintainers; [ iedame ];
    mainProgram = "xsys35c";
    platforms = lib.platforms.unix;
  };
})
