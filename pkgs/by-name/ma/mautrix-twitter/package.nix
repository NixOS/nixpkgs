{
  lib,
  buildGoModule,
  fetchFromGitHub,
  versionCheckHook,
}:

buildGoModule (finalAttrs: {
  pname = "mautrix-twitter";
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
    repo = "twitter";
    tag = finalAttrs.tag;
    hash = "sha256-imHQstzCJxu+QdQoNTz4vzDmzZSGgVj5qijrua5N2OU=";
  };

  vendorHash = "sha256-dkPsNG0EzEf8eI/jLRvY9AutA0M22KLLgN4MtiOENvE=";

  ldflags = [
    "-X"
    "main.Tag=${finalAttrs.tag}"
  ];

  doCheck = true;

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;

  passthru.updateScript = ./update.sh;

  meta = {
    homepage = "https://github.com/mautrix/twitter";
    description = "Matrix-Twitter DM puppeting bridge";
    license = lib.licenses.agpl3Plus;
    maintainers = with lib.maintainers; [
      logn
    ];
    mainProgram = "mautrix-twitter";
  };
})
