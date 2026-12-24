{
  lib,
  zig,
  stdenvNoCC,
}:
lib.extendMkDerivation {
  constructDrv = stdenvNoCC.mkDerivation;

  excludeDrvArgNames = [
    "hash"
    "fetchAll"
  ];

  extendDrvArgs =
    finalAttrs:
    {
      pname,
      version,
      name ? "${pname}-${version}",
      fetchAll ? false,
      hash ? lib.fakeHash,
      nativeBuildInputs ? [ ],
      ...
    }:
    {
      name = "${name}-zig-deps";

      nativeBuildInputs = [ zig ] ++ nativeBuildInputs;

      outputHashMode = "recursive";
      outputHash = if hash == "" then lib.fakeHash else hash;

      dontConfigure = true;
      dontFixup = true;

      buildPhase = ''
        runHook preBuild

        export ZIG_GLOBAL_CACHE_DIR=$(mktemp -d)

        # work around: https://codeberg.org/ziglang/zig/issues/31964 and https://codeberg.org/ziglang/zig/issues/35264
        # fixes builds for zig 0.16.0
        ${lib.optionalString (lib.versions.majorMinor zig.version == "0.16") ''
          mkdir -p "$ZIG_GLOBAL_CACHE_DIR/tmp"
        ''}

        zig build --fetch${lib.optionalString fetchAll "=all"}

        runHook postBuild
      '';

      installPhase = ''
        runHook preInstall
        mv "$ZIG_GLOBAL_CACHE_DIR/p" "$out"
        runHook postInstall
      '';
    };
}
