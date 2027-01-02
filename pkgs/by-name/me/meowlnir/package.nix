{
  lib,
  buildGoModule,
  fetchFromGitHub,
  olm,
  versionCheckHook,
}:

buildGoModule (finalAttrs: {
  pname = "meowlnir";
  version = "26.11";
  tag =
    let
      parts = lib.splitString "." finalAttrs.version;
    in
    "v0.${builtins.elemAt parts 0}${builtins.elemAt parts 1}.${
      if builtins.length parts == 2 then "0" else builtins.elemAt parts 2
    }";

  src = fetchFromGitHub {
    owner = "maunium";
    repo = "meowlnir";
    inherit (finalAttrs) tag;
    hash = "sha256-HOh2+ZXR8289XZdydQtD4UjOHvJ5RsEsrbThu7tfwg0=";
  };

  buildInputs = [ olm ];

  vendorHash = "sha256-imBB+KPifHq8KEmJ6zfMsJKadm/XV47scKS97XYphBc=";

  doCheck = true;
  doInstallCheck = true;
  nativeInstallCheckInputs = [ versionCheckHook ];

  passthru.updateScript = ./update.sh;

  meta = {
    homepage = "https://github.com/maunium/meowlnir";
    description = "Opinionated Matrix moderation bot";
    license = lib.licenses.agpl3Plus;
    maintainers = with lib.maintainers; [
      sumnerevans
      logn
    ];
    mainProgram = "meowlnir";
  };
})
