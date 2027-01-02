{
  stdenvNoCC,
  lib,
  php,
}@toplevel:

let
  mkComposerVendorOverride =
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
      dontPatchShebangs ? true,
      strictDeps ? true,
      __structuredAttrs ? true,
      doCheck ? true,
      doInstallCheck ? false,
      dontCheckForBrokenSymlinks ? true,
      noAuditTmpdir ? true,
      ...
    }@args:
    assert args ? pname || throw "mkComposerVendor expects pname argument.";
    assert args ? version || throw "mkComposerVendor expects version argument.";
    assert args ? src || throw "mkComposerVendor expects src argument.";
    {
      name = "${finalAttrs.pname}-composer-vendor-${finalAttrs.version}";

      # See https://github.com/NixOS/nix/issues/6660
      inherit dontPatchShebangs;

      inherit
        buildInputs
        strictDeps
        __structuredAttrs
        doCheck
        doInstallCheck
        dontCheckForBrokenSymlinks
        noAuditTmpdir
        composerLock
        composerNoDev
        composerNoPlugins
        composerNoScripts
        composerStrictValidation
        vendorHash
        ;

      nativeBuildInputs = nativeBuildInputs ++ [
        composer
        php
        php.composerHooks2.composerVendorHook
      ];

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

      outputHashMode = "recursive";
      outputHashAlgo = if finalAttrs.vendorHash != "" then null else "sha256";
      outputHash = finalAttrs.vendorHash;
    };
in
lib.extendMkDerivation {
  constructDrv = stdenvNoCC.mkDerivation;
  extendDrvArgs = mkComposerVendorOverride;
}
