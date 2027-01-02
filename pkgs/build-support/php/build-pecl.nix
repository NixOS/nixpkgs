{
  stdenv,
  lib,
  php,
  autoreconfHook,
  fetchurl,
  re2c,
  nix-update-script,
}:

lib.extendMkDerivation {
  constructDrv = stdenv.mkDerivation;
  excludeDrvArgNames = [
    "internalDeps"
    "peclDeps"
    "postPhpize"
    "sha256"
    "hash"
  ];
  extendDrvArgs =
    finalAttrs:
    {
      pname,
      version,
      internalDeps ? [ ],
      peclDeps ? [ ],
      buildInputs ? [ ],
      nativeBuildInputs ? [ ],
      postPhpize ? "",
      makeFlags ? [ ],
      src ? fetchurl (
        {
          url = "https://pecl.php.net/get/${finalAttrs.pname}-${finalAttrs.version}.tgz";
        }
        // lib.filterAttrs (
          attrName: _:
          lib.elem attrName [
            "sha256"
            "hash"
          ]
        ) args
      ),
      passthru ? { },
      ...
    }@args:
    {
      name = "php-${finalAttrs.pname}-${finalAttrs.version}";
      extensionName = finalAttrs.pname;

      inherit src;

      strictDeps = true;
      nativeBuildInputs = [
        php
        autoreconfHook
        re2c
      ]
      ++ nativeBuildInputs;
      buildInputs = [ php ] ++ peclDeps ++ buildInputs;

      makeFlags = [ "EXTENSION_DIR=$(out)/lib/php/extensions" ] ++ makeFlags;

      autoreconfPhase = ''
        phpize
        ${postPhpize}
        ${lib.concatMapStringsSep "\n" (
          dep: "mkdir -p ext; ln -s ${dep.dev}/include ext/${dep.extensionName}"
        ) internalDeps}
      '';

      checkPhase = ''
        runHook preCheck

        NO_INTERACTION=yes make test TESTS="--show-diff"

        runHook postCheck
      '';

      passthru = passthru // {
        inherit internalDeps peclDeps;

        # These flags were introduced for `nix-update` so that it can update
        # PHP extensions correctly.
        # See the corresponding PR: https://github.com/Mic92/nix-update/pull/123
        isPhpExtension = true;
        updateScript = passthru.updateScript or (nix-update-script { });
      };
    };
}
