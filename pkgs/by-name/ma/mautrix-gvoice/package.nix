{
  lib,
  buildGoModule,
  fetchFromGitHub,
  versionCheckHook,
}:

buildGoModule (finalAttrs: {
  pname = "mautrix-gvoice";
  version = "26.12";
  tag =
    let
      parts = lib.splitString "." finalAttrs.version;
    in
    "v0.${builtins.elemAt parts 0}${builtins.elemAt parts 1}.${
      if builtins.length parts == 2 then "0" else builtins.elemAt parts 2
    }";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "mautrix";
    repo = "gvoice";
    tag = finalAttrs.tag;
    hash = "sha256-ebPtplw438zx+KLCrg7WvU3BDYBoP7YjhJcDRgL8Fwc=";
  };

  vendorHash = "sha256-4xiw/jL6mSablGsqV14CPuLOP6vst/kxhbS80mLdrCU=";

  ldflags = [
    "-X"
    "main.Tag=${finalAttrs.tag}"
  ];

  doCheck = true;

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;

  passthru.updateScript = ./update.sh;

  meta = {
    homepage = "https://github.com/mautrix/gvoice";
    description = "Matrix-Google Voice DM puppeting bridge";
    license = lib.licenses.agpl3Plus;
    maintainers = with lib.maintainers; [
      logn
    ];
    mainProgram = "mautrix-gvoice";
  };
})
