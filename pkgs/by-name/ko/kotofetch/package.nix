{
  lib,
  fetchFromGitHub,
  rustPlatform,
  versionCheckHook,
}:
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "kotofetch";
  version = "0.2.24";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "hxpe-dev";
    repo = "kotofetch";
    tag = "v${finalAttrs.version}";
    hash = "sha256-hPiNb4T0D1wJymgIvqqbFCmTnvy5V062e96bLTO0/qg=";
  };

  cargoHash = "sha256-D+xZD0xZnwFOCcTkw4T+ZKsYGwaQHzUkhNncrvPyytM=";

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;

  meta = {
    description = "Minimalist fetch tool for Japanese quotes";
    mainProgram = "kotofetch";
    homepage = "https://github.com/hxpe-dev/kotofetch";
    license = lib.licenses.mit;
    platforms = lib.platforms.unix;
    maintainers = with lib.maintainers; [ yarn ];
  };
})
