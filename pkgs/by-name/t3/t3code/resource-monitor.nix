{
  darwin,
  lib,
  linkFarm,
  ps,
  rustPlatform,
  stdenv,
  t3code-unwrapped,
}:

rustPlatform.buildRustPackage {
  pname = "t3code-resource-monitor";
  inherit (t3code-unwrapped) version src;

  sourceRoot = "${t3code-unwrapped.src.name}/native/resource-monitor";

  cargoHash = "sha256-QartZALjE2BxgfKcV3CJjtG6oSNE/Vcbz2ESx1UrRbk=";

  nativeCheckInputs = lib.optionals stdenv.hostPlatform.isDarwin [
    ps
    (linkFarm "bsd-date" { "bin/date" = lib.getExe' darwin.shell_cmds "date"; })
  ];

  meta = {
    description = "Native resource diagnostics sidecar for T3 Code";
    inherit (t3code-unwrapped.meta)
      homepage
      changelog
      license
      maintainers
      platforms
      ;
    mainProgram = "t3-resource-monitor";
  };
}
