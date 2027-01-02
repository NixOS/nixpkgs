{
  pkgs,
  lib,
  zig,
  stdenvNoCC,
  runCommand,
  python3Minimal,
  cacert,
  libredirect,
}:

let
  darwinKeychain =
    runCommand "darwin-cacert.keychain"
      {
        nativeBuildInputs = [ python3Minimal ];
      }
      ''
        python3 ${./darwin-cacert-keychain.py} "${cacert}/etc/ssl/certs/ca-bundle.crt" $out
      '';
in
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

        ${lib.optionalString stdenvNoCC.hostPlatform.isDarwin ''
          export DYLD_INSERT_LIBRARIES="${libredirect}/lib/libredirect.dylib"
          export NIX_REDIRECTS="/System/Library/Keychains/SystemRootCertificates.keychain=${darwinKeychain}:/Library/Keychains/System.keychain=${darwinKeychain}"
        ''}

        zig build --fetch${lib.optionalString fetchAll "=all"}

        runHook postBuild
      '';

      installPhase = ''
        runHook preInstall
        mv "$ZIG_GLOBAL_CACHE_DIR/p" "$out"
        runHook postInstall
      '';

      passthru.tests = {
        ly-zig-deps = pkgs.ly.zigDeps;
        zls-zig-deps = pkgs.zls.zigDeps;
        cubyz-zig-deps = pkgs.cubyz.zigDeps;
        odiff-zig-deps = pkgs.odiff.zigDeps;
        flow-control-zig-deps = pkgs.flow-control.zigDeps;
      };
    };
}
