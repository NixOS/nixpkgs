{
  nix-update-script,
  stdenvNoCC,
  lib,
  php,
}@toplevel:

let
  buildComposerProjectOverride =
    finalAttrs:
    {
      php ? toplevel.php,
      composer ? php.packages.composer,
      composerLock ? null,
      vendorHash ? "",
      composerNoDev ? true,
      composerNoPlugins ? true,
      composerNoScripts ? true,
      composerStrictValidation ? true,
      buildInputs ? [ ],
      nativeBuildInputs ? [ ],
      strictDeps ? true,
      __structuredAttrs ? true,
      patches ? [ ],
      doCheck ? true,
      doInstallCheck ? true,
      dontCheckForBrokenSymlinks ? true,
      dontPatchELF ? true,
      passthru ? { },
      meta ? { },
      ...
    }@args:
    {
      inherit
        patches
        strictDeps
        __structuredAttrs
        doCheck
        doInstallCheck
        dontCheckForBrokenSymlinks
        dontPatchELF
        composerNoDev
        composerNoPlugins
        composerNoScripts
        composerStrictValidation
        ;

      nativeBuildInputs = nativeBuildInputs ++ [
        composer
        php
        php.composerHooks2.composerInstallHook
      ];

      buildInputs = buildInputs ++ [ php ];

      # Should we keep these empty phases?
      configurePhase =
        args.configurePhase or ''
          runHook preConfigure

          runHook postConfigure
        '';

      buildPhase =
        args.buildPhase or ''
          runHook preBuild

          runHook postBuild
        '';

      checkPhase =
        args.checkPhase or ''
          runHook preCheck

          runHook postCheck
        '';

      installPhase =
        args.installPhase or ''
          runHook preInstall

          runHook postInstall
        '';

      installCheckPhase =
        args.installCheckPhase or ''
          runHook preInstallCheck

          runHook postInstallCheck
        '';

      composerVendor =
        args.composerVendor or (php.mkComposerVendor (
          {
            inherit (finalAttrs)
              pname
              src
              vendorHash
              version
              composerNoDev
              composerNoPlugins
              composerNoScripts
              composerStrictValidation
              dontCheckForBrokenSymlinks
              ;
            inherit
              php
              composer
              composerLock
              ;
          }
          // lib.optionalAttrs (finalAttrs ? composerFlags) {
            inherit (finalAttrs) composerFlags;
          }
          // lib.optionalAttrs (finalAttrs ? sourceRoot) {
            inherit (finalAttrs) sourceRoot;
          }
        ));

      # Projects providing a lockfile from upstream can be automatically updated.
      passthru = passthru // {
        updateScript =
          args.passthru.updateScript or (if composerLock == null then nix-update-script { } else null);
      };

      meta = meta // {
        platforms = meta.platforms or lib.platforms.all;
      };
    };
in
lib.extendMkDerivation {
  constructDrv = stdenvNoCC.mkDerivation;
  extendDrvArgs = buildComposerProjectOverride;
}
