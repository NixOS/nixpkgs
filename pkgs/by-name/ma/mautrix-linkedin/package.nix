{
  lib,
  buildGoModule,
  fetchFromGitHub,
  versionCheckHook,
}:

buildGoModule (finalAttrs: {
  pname = "mautrix-linkedin";
  version = "26.11";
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
    repo = "linkedin";
    tag = finalAttrs.tag;
    hash = "sha256-If4IipwjrFEfAy84Ea2QWnynlbAHalX2vf3CszQaPYg=";
  };

  vendorHash = "sha256-mjL+Dyq/f1A1nShVXo0TH5VxuVFNvsG45OnUSfpW6O0=";

  ldflags = [
    "-X"
    "main.Tag=${finalAttrs.tag}"
  ];

  # will become the default at the next release, other bridges already use it
  tags = [ "goolm" ];

  doCheck = true;

  doInstallCheck = true;
  nativeInstallCheckInputs = [ versionCheckHook ];

  passthru.updateScript = ./update.sh;

  meta = {
    homepage = "https://github.com/mautrix/linkedin";
    description = "Matrix-LinkedIn DM puppeting bridge";
    license = lib.licenses.agpl3Plus;
    maintainers = with lib.maintainers; [
      logn
    ];
    mainProgram = "mautrix-linkedin";
  };
})
