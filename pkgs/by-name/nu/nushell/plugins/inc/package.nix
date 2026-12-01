{
  stdenv,
  lib,
  rustPlatform,
  nushell,
  nix-update-script,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "nu_plugin_inc";
  inherit (nushell)
    version
    src
    cargoHash
    ;

  __structuredAttrs = true;

  nativeBuildInputs = lib.optionals stdenv.cc.isClang [ rustPlatform.bindgenHook ];

  buildAndTestSubdir = "crates/nu_plugin_inc";

  passthru.updateScript = nix-update-script {
    # Skip the version check and only check the hash because we inherit version from nushell.
    extraArgs = [ "--version=skip" ];
  };

  meta = {
    description = "Nushell plugin to increment versions";
    mainProgram = "nu_plugin_inc";
    homepage = "https://github.com/nushell/nushell/tree/${finalAttrs.version}/crates/nu_plugin_inc";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ creepycode ];
  };
})
