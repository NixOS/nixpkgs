{
  stdenv,
  rustPlatform,
  buildGhidraExtension,
  kuna,
}:
let
  ghidraPlatforms = {
    x86_64-linux = "linux_x86_64";
    aarch64-linux = "linux_arm_64";
    aarch64-darwin = "mac_arm_64";
  };

  backend = rustPlatform.buildRustPackage {
    pname = "kuna-ghidra";
    inherit (kuna)
      version
      src
      cargoDeps
      cargoRoot
      buildAndTestSubdir
      ;

    env.KUNA_VERSION = kuna.version;
    cargoBuildFlags = [
      "-p"
      "kuna-ghidra"
    ];
    doCheck = false;
    meta.mainProgram = "kuna_ghidra";
  };
in
buildGhidraExtension (finalAttrs: {
  pname = "kuna-decompiler";
  inherit (kuna) version src;
  sourceRoot = "${kuna.src.name}/integrations/ghidra/KunaDecompiler";

  preBuild = ''
    # The plugin resolves its backend by the upstream Gradle module name.
    substituteInPlace settings.gradle \
      --replace-fail 'rootProject.name = "${finalAttrs.pname}"' ""

    install -Dm755 ${backend}/bin/kuna_ghidra \
      os/${ghidraPlatforms.${stdenv.hostPlatform.system}}/kuna_ghidra
  '';

  meta = {
    description = "Alternative native decompiler backend for Ghidra";
    inherit (kuna.meta) homepage license maintainers;
    platforms = builtins.attrNames ghidraPlatforms;
  };
})
